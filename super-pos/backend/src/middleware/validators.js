exports.validate = (type) => {
  return (req, res, next) => {
    const errors = [];

    switch (type) {
      case 'register':
        if (!req.body.username || req.body.username.length < 3) {
          errors.push('Username must be at least 3 characters');
        }
        if (!req.body.password || req.body.password.length < 6) {
          errors.push('Password must be at least 6 characters');
        }
        if (!req.body.fullName) {
          errors.push('Full name is required');
        }
        break;

      case 'login':
        if (!req.body.username) {
          errors.push('Username is required');
        }
        if (!req.body.password) {
          errors.push('Password is required');
        }
        break;

      case 'product':
        if (!req.body.name) errors.push('Product name is required');
        if (!req.body.sellingPrice || req.body.sellingPrice <= 0) {
          errors.push('Valid selling price is required');
        }
        break;
    }

    if (errors.length > 0) {
      return res.status(400).json({ errors });
    }

    next();
  };
};