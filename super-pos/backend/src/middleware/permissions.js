// Role-based permission check
exports.checkPermission = (permission) => {
  return (req, res, next) => {
    const { role } = req.user;

    const rolePermissions = {
      admin: ['*'],  // Admin can do everything
      manager: [
        'can_create_sale',
        'can_view_reports',
        'can_manage_products',
        'can_manage_customers',
        'can_process_return',
        'can_give_discount'
      ],
      cashier: [
        'can_create_sale',
        'can_process_return',
        'can_give_discount'
      ],
      accountant: [
        'can_view_reports',
        'can_manage_accounting'
      ],
      storekeeper: [
        'can_manage_products',
        'can_manage_inventory'
      ]
    };

    const allowed = rolePermissions[role] || [];

    if (allowed.includes('*') || allowed.includes(permission)) {
      return next();
    }

    return res.status(403).json({ 
      error: 'You do not have permission to perform this action' 
    });
  };
};

// Restrict to specific roles
exports.restrictTo = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ 
        error: 'You do not have permission to access this resource' 
      });
    }
    next();
  };
};