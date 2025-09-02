// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title VotingDAO
 * @dev A simple DAO voting contract for proposals and voting
 */
contract VotingDAO {
    struct Proposal {
        string description;
        uint voteCount;
        bool active;
    }

    Proposal[] public proposals;
    mapping(uint => mapping(address => bool)) public hasVoted;

    event ProposalCreated(uint id, string description);
    event Voted(uint proposalId, address voter);
    event ProposalEnded(uint proposalId);

    /**
     * @dev Create a new proposal
     * @param description The description of the proposal
     */
    function createProposal(string memory description) external {
        proposals.push(Proposal({
            description: description,
            voteCount: 0,
            active: true
        }));

        uint proposalId = proposals.length - 1;
        emit ProposalCreated(proposalId, description);
    }

    /**
     * @dev Vote on a proposal
     * @param proposalId The ID of the proposal to vote on
     */
    function vote(uint proposalId) external {
        require(proposalId < proposals.length, "Invalid proposal ID");
        require(proposals[proposalId].active, "Proposal is not active");
        require(!hasVoted[proposalId][msg.sender], "Already voted");

        hasVoted[proposalId][msg.sender] = true;
        proposals[proposalId].voteCount++;

        emit Voted(proposalId, msg.sender);
    }

    /**
     * @dev End a proposal (mark as inactive)
     * @param proposalId The ID of the proposal to end
     */
    function endProposal(uint proposalId) external {
        require(proposalId < proposals.length, "Invalid proposal ID");
        require(proposals[proposalId].active, "Proposal already ended");

        proposals[proposalId].active = false;

        emit ProposalEnded(proposalId);
    }

    /**
     * @dev Get the winning proposal (highest vote count among active proposals)
     * @return winningId The ID of the winning proposal
     */
    function getWinningProposal() external view returns (uint winningId) {
        uint highestVotes = 0;
        uint winner = type(uint).max; // default to "no winner"

        for (uint i = 0; i < proposals.length; i++) {
            if (proposals[i].active && proposals[i].voteCount > highestVotes) {
                highestVotes = proposals[i].voteCount;
                winner = i;
            }
        }

        return winner;
    }

    /**
     * @dev Get proposal details
     * @param proposalId The ID of the proposal
     * @return description The proposal description
     * @return voteCount The number of votes
     * @return active Whether the proposal is active
     */
    function getProposal(uint proposalId) external view returns (string memory description, uint voteCount, bool active) {
        require(proposalId < proposals.length, "Invalid proposal ID");
        Proposal memory p = proposals[proposalId];
        return (p.description, p.voteCount, p.active);
    }

    /**
     * @dev Get total number of proposals
     * @return The total number of proposals
     */
    function getProposalCount() external view returns (uint) {
        return proposals.length;
    }

    /**
     * @dev Check if an address has voted on a specific proposal
     * @param proposalId The ID of the proposal
     * @param voter The address to check
     * @return Whether the address has voted
     */
    function hasVotedOnProposal(uint proposalId, address voter) external view returns (bool) {
        require(proposalId < proposals.length, "Invalid proposal ID");
        return hasVoted[proposalId][voter];
    }
}
