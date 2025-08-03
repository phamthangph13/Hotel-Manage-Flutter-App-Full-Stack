const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  dim: '\x1b[2m',
  red: '\x1b[31m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  magenta: '\x1b[35m',
  cyan: '\x1b[36m',
  white: '\x1b[37m'
};

class Logger {
  constructor() {
    this.isDevelopment = process.env.NODE_ENV === 'development';
  }

  formatMessage(level, message, data = null) {
    const timestamp = new Date().toISOString();
    const prefix = `[${timestamp}] [${level.toUpperCase()}]`;
    
    let formattedMessage = `${prefix} ${message}`;
    
    if (data && typeof data === 'object') {
      formattedMessage += `\n${JSON.stringify(data, null, 2)}`;
    } else if (data) {
      formattedMessage += ` ${data}`;
    }
    
    return formattedMessage;
  }

  info(message, data = null) {
    const formattedMessage = this.formatMessage('info', message, data);
    if (this.isDevelopment) {
      console.log(`${colors.cyan}${formattedMessage}${colors.reset}`);
    } else {
      console.log(formattedMessage);
    }
  }

  error(message, data = null) {
    const formattedMessage = this.formatMessage('error', message, data);
    if (this.isDevelopment) {
      console.error(`${colors.red}${formattedMessage}${colors.reset}`);
    } else {
      console.error(formattedMessage);
    }
  }

  warn(message, data = null) {
    const formattedMessage = this.formatMessage('warn', message, data);
    if (this.isDevelopment) {
      console.warn(`${colors.yellow}${formattedMessage}${colors.reset}`);
    } else {
      console.warn(formattedMessage);
    }
  }

  debug(message, data = null) {
    if (this.isDevelopment) {
      const formattedMessage = this.formatMessage('debug', message, data);
      console.log(`${colors.magenta}${formattedMessage}${colors.reset}`);
    }
  }

  success(message, data = null) {
    const formattedMessage = this.formatMessage('success', message, data);
    if (this.isDevelopment) {
      console.log(`${colors.green}${formattedMessage}${colors.reset}`);
    } else {
      console.log(formattedMessage);
    }
  }
}

module.exports = {
  logger: new Logger()
};