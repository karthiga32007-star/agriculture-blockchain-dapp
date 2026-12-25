// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Agriculture supply system with escrow
/// @notice Farmers list produce, buyers pay into escrow, farmer ships,
///         buyer confirms delivery and the payment is released to the farmer.
contract Agriculture {
    enum Status { Listed, Purchased, Shipped, Delivered, Cancelled }

    struct Produce {
        uint256 id;
        address farmer;
        string name;
        string location;
        uint256 quantity;   // in kg
        uint256 price;      // total price in wei
        address buyer;
        uint256 listedAt;
        Status status;
    }

    Produce[] private produces;

    event ProduceListed(uint256 indexed id, address indexed farmer, string name, uint256 quantity, uint256 price);
    event ProducePurchased(uint256 indexed id, address indexed buyer, uint256 amount);
    event ProduceShipped(uint256 indexed id);
    event ProduceDelivered(uint256 indexed id, address indexed farmer, uint256 amount);
    event ListingCancelled(uint256 indexed id);

    modifier exists(uint256 id) {
        require(id < produces.length, "Produce does not exist");
        _;
    }

    function listProduce(
        string calldata name,
        string calldata location,
        uint256 quantity,
        uint256 price
    ) external returns (uint256) {
        require(bytes(name).length > 0, "Name required");
        require(quantity > 0, "Quantity must be > 0");
        require(price > 0, "Price must be > 0");

        uint256 id = produces.length;
        produces.push(
            Produce(id, msg.sender, name, location, quantity, price, address(0), block.timestamp, Status.Listed)
        );
        emit ProduceListed(id, msg.sender, name, quantity, price);
        return id;
    }

    function buyProduce(uint256 id) external payable exists(id) {
        Produce storage p = produces[id];
        require(p.status == Status.Listed, "Not available");
        require(msg.sender != p.farmer, "Farmer cannot buy own produce");
        require(msg.value == p.price, "Send the exact price");

        p.buyer = msg.sender;
        p.status = Status.Purchased;
        emit ProducePurchased(id, msg.sender, msg.value);
    }

    function markShipped(uint256 id) external exists(id) {
        Produce storage p = produces[id];
        require(msg.sender == p.farmer, "Only farmer");
        require(p.status == Status.Purchased, "Not purchased");

        p.status = Status.Shipped;
        emit ProduceShipped(id);
    }

    function confirmDelivery(uint256 id) external exists(id) {
        Produce storage p = produces[id];
        require(msg.sender == p.buyer, "Only buyer");
        require(p.status == Status.Shipped, "Not shipped");

        p.status = Status.Delivered;
        (bool ok, ) = payable(p.farmer).call{value: p.price}("");
        require(ok, "Payment failed");
        emit ProduceDelivered(id, p.farmer, p.price);
    }

    function cancelListing(uint256 id) external exists(id) {
        Produce storage p = produces[id];
        require(msg.sender == p.farmer, "Only farmer");
        require(p.status == Status.Listed, "Cannot cancel now");

        p.status = Status.Cancelled;
        emit ListingCancelled(id);
    }

    function getProduce(uint256 id) external view exists(id) returns (Produce memory) {
        return produces[id];
    }

    function getAllProduce() external view returns (Produce[] memory) {
        return produces;
    }

    function produceCount() external view returns (uint256) {
        return produces.length;
    }
}
