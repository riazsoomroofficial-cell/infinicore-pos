exports.checkPermission = (permission) => {
  return (req, res, next) => {
    const { role } = req.user;

    const permissions = {
      admin: ['*'],
      manager: ['can_create_sale', 'can_view_reports', 'can_manage_products', 'can_give_discount'],
      cashier: ['can_create_sale', 'can_give_discount']
    };

    const allowed = permissions[role] || [];

    if (allowed.includes('*') || allowed.includes(permission)) {
      return next();
    }

    return res.status(403).json({ error: 'Permission denied' });
  };
};