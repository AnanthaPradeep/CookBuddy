const { z } = require("zod");

const paginationSchema = z.object({
  page: z.string().optional(),
  limit: z.string().optional(),
});

const dishesQuerySchema = paginationSchema.extend({
  region: z.string().optional(),
  country: z.string().optional(),
  cuisine: z.string().optional(),
  difficulty: z.string().optional(),
  maxCookTime: z.string().optional(),
  isVeg: z.string().optional(),
  isPopular: z.string().optional(),
});

const searchQuerySchema = paginationSchema.extend({
  q: z.string().min(1),
  lang: z.string().optional(),
});

const countriesQuerySchema = z.object({
  region: z.string().optional(),
});

const cuisinesQuerySchema = z.object({
  country: z.string().optional(),
});

module.exports = {
  paginationSchema,
  dishesQuerySchema,
  searchQuerySchema,
  countriesQuerySchema,
  cuisinesQuerySchema,
};
