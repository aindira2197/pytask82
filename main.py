class FeatureFlag:
    def __init__(self, name, enabled=False):
        self.name = name
        self.enabled = enabled

    def enable(self):
        self.enabled = True

    def disable(self):
        self.enabled = False

    def is_enabled(self):
        return self.enabled


class FeatureFlagManager:
    def __init__(self):
        self.flags = {}

    def add_flag(self, name, enabled=False):
        self.flags[name] = FeatureFlag(name, enabled)

    def remove_flag(self, name):
        if name in self.flags:
            del self.flags[name]

    def enable_flag(self, name):
        if name in self.flags:
            self.flags[name].enable()

    def disable_flag(self, name):
        if name in self.flags:
            self.flags[name].disable()

    def is_flag_enabled(self, name):
        if name in self.flags:
            return self.flags[name].is_enabled()
        return False


class Application:
    def __init__(self):
        self.flag_manager = FeatureFlagManager()

    def run(self):
        self.flag_manager.add_flag('new_feature', True)
        if self.flag_manager.is_flag_enabled('new_feature'):
            print('New feature is enabled')
        else:
            print('New feature is disabled')


class UserController:
    def __init__(self, app):
        self.app = app

    def create_user(self):
        if self.app.flag_manager.is_flag_enabled('new_feature'):
            print('Creating user with new feature')
        else:
            print('Creating user without new feature')


class OrderController:
    def __init__(self, app):
        self.app = app

    def create_order(self):
        if self.app.flag_manager.is_flag_enabled('new_feature'):
            print('Creating order with new feature')
        else:
            print('Creating order without new feature')


app = Application()
app.run()
user_controller = UserController(app)
user_controller.create_user()
order_controller = OrderController(app)
order_controller.create_order()
app.flag_manager.disable_flag('new_feature')
if app.flag_manager.is_flag_enabled('new_feature'):
    print('New feature is enabled')
else:
    print('New feature is disabled')