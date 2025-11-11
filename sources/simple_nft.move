/*
/// Module: nft_collections
module nft_collections::nft_collections;
*/

// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions


module nft_collections::simple_nft {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::TxContext;
    use std::string::{Self, String};
    use sui::event;

    /// The NFT object that will be minted
    public struct SimpleNFT has key, store {
        id: UID,
        name: String,
        description: String,
        image_url: String,
        creator: address,
    }

    /// Collection capability - allows holder to mint NFTs
    public struct MintCap has key, store {
        id: UID,
        collection_name: String,
        total_minted: u64,
    }

    /// Event emitted when an NFT is minted
    public struct NFTMinted has copy, drop {
        nft_id: address,
        name: String,
        minted_by: address,
    }

    /// Initialize the collection and create a mint capability
    /// This runs once when the module is published
    fun init(ctx: &mut TxContext) {
        let mint_cap = MintCap {
            id: object::new(ctx),
            collection_name: string::utf8(b"My First NFT Collection"),
            total_minted: 0,
        };
        
        transfer::transfer(mint_cap, ctx.sender());
    }

    /// Mint a new NFT
    /// Requires the MintCap to ensure only authorized minters can create NFTs
    public fun mint_nft(
        mint_cap: &mut MintCap,
        name: vector<u8>,
        description: vector<u8>,
        image_url: vector<u8>,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let nft = SimpleNFT {
            id: object::new(ctx),
            name: string::utf8(name),
            description: string::utf8(description),
            image_url: string::utf8(image_url),
            creator: ctx.sender(),
        };

        let nft_id = object::uid_to_address(&nft.id);
        
        // Update collection stats
        mint_cap.total_minted = mint_cap.total_minted + 1;

        // Emit event
        event::emit(NFTMinted {
            nft_id,
            name: nft.name,
            minted_by: ctx.sender(),
        });

        // Transfer NFT to recipient
        transfer::public_transfer(nft, recipient);
    }

    /// Transfer an NFT to another address
    public fun transfer_nft(
        nft: SimpleNFT,
        recipient: address,
    ) {
        transfer::public_transfer(nft, recipient);
    }

    /// Update the NFT's description (only owner can call this via transaction)
    public fun update_description(
        nft: &mut SimpleNFT,
        new_description: vector<u8>,
    ) {
        nft.description = string::utf8(new_description);
    }

    /// Burn/delete an NFT permanently
    public fun burn_nft(nft: SimpleNFT) {
        let SimpleNFT { id, name: _, description: _, image_url: _, creator: _ } = nft;
        object::delete(id);
    }

    // === View Functions ===
    
    /// Get the NFT's name
    public fun name(nft: &SimpleNFT): String {
        nft.name
    }

    /// Get the NFT's description
    public fun description(nft: &SimpleNFT): String {
        nft.description
    }

    /// Get the NFT's image URL
    public fun image_url(nft: &SimpleNFT): String {
        nft.image_url
    }

    /// Get the NFT's creator address
    public fun creator(nft: &SimpleNFT): address {
        nft.creator
    }

    /// Get total minted count from MintCap
    public fun total_minted(mint_cap: &MintCap): u64 {
        mint_cap.total_minted
    }
}