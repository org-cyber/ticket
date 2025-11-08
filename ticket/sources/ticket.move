module ticket::ticket {
    use sui::event;
    use sui::tx_context;
    use std::ascii;

    /// A transferable ticket that can be owned and sent to others
    public struct Ticket has key, store {
        id: UID,
        event_name: ascii::String,
        seat_number: u64,
        price: u64,
    }

    /// Event emitted when a ticket is created
    public struct TicketCreated has copy, drop {
        event_name: ascii::String,
        seat_number: u64,
        owner: address,
        price: u64,
    }

    /// Event emitted when a ticket is transferred
    public struct TicketTransferred has copy, drop {
        event_name: ascii::String,
        seat_number: u64,
        from: address,
        to: address,
    }

    /// Create a new ticket and transfer it to the initial owner
    public fun create_ticket(
        event_name: ascii::String,
        seat_number: u64,
        price: u64,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let ticket = Ticket {
            id: object::new(ctx),
            event_name,
            seat_number,
            price,
        };

        transfer::transfer(ticket, recipient);

        event::emit(TicketCreated {
            event_name,
            seat_number,
            owner: recipient,
            price,
        });
    }

    /// Transfer a ticket to another address
    public fun transfer_ticket(
        ticket: Ticket, 
        recipient: address,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        
        event::emit(TicketTransferred {
            event_name: ticket.event_name,
            seat_number: ticket.seat_number,
            from: sender,
            to: recipient,
        });

        transfer::transfer(ticket, recipient);
    }

    /// Get event name from a ticket
    public fun get_event_name(ticket: &Ticket): &ascii::String {
        &ticket.event_name
    }

    /// Get seat number from a ticket
    public fun get_seat_number(ticket: &Ticket): u64 {
        ticket.seat_number
    }

    /// Get price from a ticket
    public fun get_price(ticket: &Ticket): u64 {
        ticket.price
    }
}