// Backup and Recovery System for Spell Bee Application
// This provides additional safety features for competition use

class SpellBeeBackup {
  constructor() {
    this.backupKey = "spellbee_backup";
    this.maxBackups = 5;
    this.init();
  }

  init() {
    // Create backup on page load
    this.createBackup();

    // Create backup every 30 seconds
    setInterval(() => {
      this.createBackup();
    }, 30000);
  }

  createBackup() {
    try {
      const backupData = {
        timestamp: Date.now(),
        url: window.location.href,
        userAgent: navigator.userAgent,
        localStorage: this.getLocalStorageData(),
        sessionStorage: this.getSessionStorageData(),
      };

      const backups = this.getBackups();
      backups.unshift(backupData);

      // Keep only the latest backups
      if (backups.length > this.maxBackups) {
        backups.splice(this.maxBackups);
      }

      localStorage.setItem(this.backupKey, JSON.stringify(backups));
    } catch (error) {
      console.warn("Backup creation failed:", error);
    }
  }

  getBackups() {
    try {
      const backups = localStorage.getItem(this.backupKey);
      return backups ? JSON.parse(backups) : [];
    } catch (error) {
      console.warn("Failed to retrieve backups:", error);
      return [];
    }
  }

  getLocalStorageData() {
    const data = {};
    try {
      for (let i = 0; i < localStorage.length; i++) {
        const key = localStorage.key(i);
        if (key && !key.startsWith("spellbee_")) {
          data[key] = localStorage.getItem(key);
        }
      }
    } catch (error) {
      console.warn("Failed to get localStorage data:", error);
    }
    return data;
  }

  getSessionStorageData() {
    const data = {};
    try {
      for (let i = 0; i < sessionStorage.length; i++) {
        const key = sessionStorage.key(i);
        if (key) {
          data[key] = sessionStorage.getItem(key);
        }
      }
    } catch (error) {
      console.warn("Failed to get sessionStorage data:", error);
    }
    return data;
  }

  // Recovery functions
  recoverFromBackup(backupIndex = 0) {
    try {
      const backups = this.getBackups();
      if (backups.length === 0) {
        throw new Error("No backups available");
      }

      const backup = backups[backupIndex];
      if (!backup) {
        throw new Error("Backup not found");
      }

      // Restore localStorage data
      Object.entries(backup.localStorage).forEach(([key, value]) => {
        localStorage.setItem(key, value);
      });

      // Restore sessionStorage data
      Object.entries(backup.sessionStorage).forEach(([key, value]) => {
        sessionStorage.setItem(key, value);
      });

      return {
        success: true,
        message: `Recovered from backup created at ${new Date(
          backup.timestamp
        ).toLocaleString()}`,
        backup,
      };
    } catch (error) {
      return {
        success: false,
        message: `Recovery failed: ${error.message}`,
        error,
      };
    }
  }

  // System health check
  performHealthCheck() {
    const health = {
      timestamp: Date.now(),
      localStorage: this.checkLocalStorage(),
      sessionStorage: this.checkSessionStorage(),
      network: this.checkNetwork(),
      memory: this.checkMemory(),
      backups: this.getBackups().length,
    };

    return health;
  }

  checkLocalStorage() {
    try {
      const testKey = "spellbee_test";
      localStorage.setItem(testKey, "test");
      localStorage.removeItem(testKey);
      return { status: "healthy", available: true };
    } catch (error) {
      return { status: "error", available: false, error: error.message };
    }
  }

  checkSessionStorage() {
    try {
      const testKey = "spellbee_test";
      sessionStorage.setItem(testKey, "test");
      sessionStorage.removeItem(testKey);
      return { status: "healthy", available: true };
    } catch (error) {
      return { status: "error", available: false, error: error.message };
    }
  }

  checkNetwork() {
    return {
      status: navigator.onLine ? "online" : "offline",
      connection: navigator.connection
        ? {
            effectiveType: navigator.connection.effectiveType,
            downlink: navigator.connection.downlink,
          }
        : null,
    };
  }

  checkMemory() {
    if (performance.memory) {
      return {
        used: Math.round(performance.memory.usedJSHeapSize / 1048576),
        total: Math.round(performance.memory.totalJSHeapSize / 1048576),
        limit: Math.round(performance.memory.jsHeapSizeLimit / 1048576),
      };
    }
    return { status: "not_available" };
  }

  // Emergency recovery
  emergencyRecovery() {
    try {
      // Clear all application data
      localStorage.clear();
      sessionStorage.clear();

      // Reload the page
      window.location.reload();

      return { success: true, message: "Emergency recovery initiated" };
    } catch (error) {
      return {
        success: false,
        message: `Emergency recovery failed: ${error.message}`,
      };
    }
  }

  // Get system status for debugging
  getSystemStatus() {
    return {
      backups: this.getBackups().length,
      health: this.performHealthCheck(),
      browser: {
        userAgent: navigator.userAgent,
        language: navigator.language,
        platform: navigator.platform,
        cookieEnabled: navigator.cookieEnabled,
      },
      screen: {
        width: window.screen.width,
        height: window.screen.height,
        colorDepth: window.screen.colorDepth,
      },
    };
  }
}

// Export for use in components
export default SpellBeeBackup;

// Auto-initialize backup system
if (typeof window !== "undefined") {
  window.spellBeeBackup = new SpellBeeBackup();
}
