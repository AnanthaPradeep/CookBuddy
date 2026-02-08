function mapDish(dish) {
  return {
    id: dish._id?.toString() || dish.id,
    name: dish.name || {},
    region: dish.region || "",
    country: dish.country || "",
    cuisine: dish.cuisine || "",
    difficulty: dish.difficulty || "",
    cookTime: dish.cookTime || 0,
    isVeg: dish.isVeg ?? false,
    isPopular: dish.isPopular ?? false,
    ingredients: dish.ingredients || [],
    steps: dish.steps || [],
    tips: dish.tips || [],
    images: dish.images || [],
    videoUrl: dish.videoUrl || null,
    updatedAt: dish.updatedAt || new Date().toISOString(),
  };
}

module.exports = { mapDish };
