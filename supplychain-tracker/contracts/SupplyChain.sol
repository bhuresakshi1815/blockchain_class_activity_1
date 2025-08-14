// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";

contract SupplyChain is AccessControl {
    bytes32 public constant MANUFACTURER_ROLE = keccak256("MANUFACTURER_ROLE");
    bytes32 public constant COURIER_ROLE = keccak256("COURIER_ROLE");
    bytes32 public constant RECIPIENT_ROLE = keccak256("RECIPIENT_ROLE");

    enum State { Created, InTransit, Delivered, Cancelled }

    struct Item {
        string description;
        State state;
        address creator;
        address currentHolder;
        bool exists;
    }

    mapping(bytes32 => Item) private items;

    event ItemCreated(bytes32 indexed itemId, address indexed creator, string description);
    event ItemPickedUp(bytes32 indexed itemId, address indexed by);
    event ItemDelivered(bytes32 indexed itemId, address indexed to);
    event ItemCancelled(bytes32 indexed itemId, address indexed by);

    constructor(address admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    function createItem(bytes32 itemId, string calldata description, address initialHolder)
        external
        onlyRole(MANUFACTURER_ROLE)
    {
        require(!items[itemId].exists, "Item already exists");
        items[itemId] = Item({
            description: description,
            state: State.Created,
            creator: msg.sender,
            currentHolder: initialHolder,
            exists: true
        });
        emit ItemCreated(itemId, msg.sender, description);
    }

    function pickupItem(bytes32 itemId) external onlyRole(COURIER_ROLE) {
        Item storage it = items[itemId];
        require(it.exists, "Unknown item");
        require(it.state == State.Created, "Not in Created state");
        it.state = State.InTransit;
        it.currentHolder = msg.sender;
        emit ItemPickedUp(itemId, msg.sender);
    }

    function deliverItem(bytes32 itemId) external onlyRole(RECIPIENT_ROLE) {
        Item storage it = items[itemId];
        require(it.exists, "Unknown item");
        require(it.state == State.InTransit, "Not in transit");
        it.state = State.Delivered;
        it.currentHolder = msg.sender;
        emit ItemDelivered(itemId, msg.sender);
    }

    function cancelItem(bytes32 itemId) external {
        Item storage it = items[itemId];
        require(it.exists, "Unknown item");
        require(it.state != State.Delivered, "Already delivered");
        require(
            hasRole(DEFAULT_ADMIN_ROLE, msg.sender) || it.creator == msg.sender,
            "Not authorized to cancel"
        );
        it.state = State.Cancelled;
        emit ItemCancelled(itemId, msg.sender);
    }

    function getItem(bytes32 itemId)
        external
        view
        returns (
            string memory description,
            State state,
            address creator,
            address holder,
            bool exists
        )
    {
        Item storage it = items[itemId];
        return (it.description, it.state, it.creator, it.currentHolder, it.exists);
    }
}
