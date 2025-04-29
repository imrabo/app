const ROUTES = {
    ROOT: '/',
    HOME: '/',
    TEAMS: '/teams',
    AUTOMATION: '/automation',
    AUTOMATION_CREATE: '/automation/create',
    DEVICES:'/devices',
    DEVICES_DETAIL:'/devices/:deviceId',
    PROFILE: '/:username',
    PROFILE_ORG: '/organization/:username',
    INTERGRATION:'/integration',
    SETTING:'/settings',



    HELP_CENTER:'/support/help-center',
    FAQs:'/support/FAQs',
    CONTACT:'/support/contact',

    LOG_IN:'log-in',
    SIGN_UP:'sign-up',
    FORGOT_PASSWORD:'forgot-password',
    RESET_PASSWORD:'reset-password',
    VERIFICATION:'verification',


    INVITE: 'invite',
    NOT_FOUND:'*'
    
  };
  
  export default ROUTES;
  