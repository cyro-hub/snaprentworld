export const ReactionTypes = {
  LIKE: "LIKE",
  DISLIKE: "DISLIKE",
  NONE: "NONE",
} as const;

export type ReactionType = (typeof ReactionTypes)[keyof typeof ReactionTypes];
