// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.9;

import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";


contract ucc is UUPSUpgradeable, OwnableUpgradeable {

// Data structures used in the contract
    struct caccount
    {
        string name;
        uint creditlimit;
        uint creditused;
        uint totrp;
        bool trust;
    }

    struct daccount
    {
        string name;
        uint debitbal;
    }

    mapping (address=>caccount) public caccounts;
    mapping (address=>daccount) public daccounts;
    address chair;

// This function is to ensure secure contract upgrades. Only the contract owner is allowed to initiate upgrades
function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

// This function realizes Algorithm 1 in the paper
function initialize(address[] memory caccaddresses, address[] memory daccaddresses, string[] memory accnames) public initializer {
        __Ownable_init(msg.sender);
        // __UUPSUpgradeable_init();   This is commented out since in modern version of OpenZeppelin Contracts Upgradeable it has an empty body
        chair = msg.sender;
        
        for(uint i=0; i<caccaddresses.length; i++)
       {
        caccounts[caccaddresses[i]].name = accnames[i];
        caccounts[caccaddresses[i]].creditlimit = address(caccaddresses[i]).balance;
        caccounts[caccaddresses[i]].creditused = 0;
        caccounts[caccaddresses[i]].totrp = 1000;
        caccounts[caccaddresses[i]].trust = true;
        
        daccounts[daccaddresses[i]].name = accnames[i];
        daccounts[daccaddresses[i]].debitbal = address(daccaddresses[i]).balance;
        }
}

receive() external payable {}

// This function realizes Algorithm 2 in the paper
function payproduct(uint product, address payable spto) public payable
{
         uint temp;
         require((caccounts[msg.sender].creditlimit-caccounts[msg.sender].creditused)>=msg.value,"Insufficient credit");
         
         caccounts[msg.sender].creditused += msg.value;
         caccounts[msg.sender].creditlimit -= msg.value;
         //spto.transfer(msg.value);   This is commented out because send() and transfer() methods have become deprecated since early 2026. call() method is used instead.
         (bool success, ) = spto.call{value:msg.value}("");
         require(success,"ETH transfer failed");

         if(product == 1 || product == 2 || product == 3 || product == 4)  // retail
         {
             temp = msg.value/1000000000000000000;
             caccounts[msg.sender].totrp += temp * 10;
         }
         else if (product == 5)
         {
            temp = msg.value/1000000000;
            caccounts[msg.sender].creditlimit += temp;
            //payable(msg.sender).transfer(temp);  Commented out for the same deprecated reason
            (bool success1, ) = payable(msg.sender).call{value:temp}("");
            require(success1,"ETH transfer failed");
        }
}

// This function realizes Algorithm 3 in the paper  
function paydues(address payable to1) public payable {
        if(daccounts[msg.sender].debitbal < caccounts[to1].creditused)
        {
            caccounts[to1].trust=false;
        }

         require(daccounts[msg.sender].debitbal >= msg.value,"Insufficient balance");
         
         caccounts[to1].creditused -= msg.value;
         caccounts[to1].creditlimit += msg.value;
         daccounts[msg.sender].debitbal -= msg.value;
         //to1.transfer(msg.value);  Commented out for the same deprecated reason
         (bool success2, ) = to1.call{value:msg.value}("");
         require(success2,"ETH transfer failed");
}

// This function realizes Algorithm 4 in the paper
function retrievecaccount(address a) public view returns (caccount memory) {
             require(msg.sender==chair,"The caller is not chair");
             return caccounts[a];
}

// This function realizes Algorithm 4 in the paper
function retrievedaccount(address a) public view returns (daccount memory) {
             require(msg.sender==chair,"The caller is not chair");
             return daccounts[a];
}

// This function realizes Algorithm 5 in the paper
function changecreditlimit(address a) public 
{
        require(msg.sender==chair, "The caller is not chair");
        require(caccounts[a].trust!=false, "He is not trustable");
        caccounts[a].creditlimit *= 2;
}
}