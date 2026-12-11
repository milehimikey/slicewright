model "Book Club"

persona Member

context Proposals

storyline "Pick the next book" {
  slice "Propose Book" {
    ui Proposal Form @Member
    command Propose Book note "slices/propose-book.md" {
      memberId: UUID
      title: string
      author: string
    }
    invariant INV-PB-1 "A member cannot propose the same title twice"
    invariant INV-PB-2 "Title and author are both required"
    event Book Proposed @Proposals {
      proposalId: UUID assigned
      memberId: UUID tag
      title: string
      author: string
      proposedAt: datetime assigned
    }
  }

  slice "Proposed Books" {
    view Proposed Books from "Book Proposed" note "slices/proposed-books.md" {
      proposalId: UUID
      memberId: UUID
      title: string
      author: string
      proposedAt: datetime
    }
    ui Proposal List @Member
  }
}
