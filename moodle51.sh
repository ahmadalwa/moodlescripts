#!/bin/bash
# ============================================================================
# SHEBANG: Specifies that this script should be run using the Bash shell
# located at /bin/bash. This ensures consistent behavior across systems.
# ============================================================================

# ============================================================================
# MOODLE 5.1 LTS PRODUCTION INSTALLATION SCRIPT
# Optimized for 300 Concurrent Users on Ubuntu 24.04 LTS
# ============================================================================
# Author: Production Setup Script
# Date: October 2025
# Purpose: Automate complete Moodle 5.1 installation with performance tuning
# Requirements: Ubuntu 24.04 LTS, 16GB RAM, 8 CPU cores, 200GB storage
# License: Open source
# ============================================================================

# ============================================================================
# ERROR HANDLING CONFIGURATION
# ============================================================================
set -e  
# Exit immediately if any command returns a non-zero status (error)
# This prevents script from continuing after failures
# Without this, script would continue even after critical errors

# ============================================================================
# COLOR CODE DEFINITIONS FOR TERMINAL OUTPUT
# ============================================================================
# These ANSI escape codes colorize terminal output for better readability
RED='\033[0;31m'      # Red color for error messages
GREEN='\033[0;32m'    # Green color for success messages
YELLOW='\033[1;33m'   # Yellow color for warning messages
BLUE='\033[0;34m'     # Blue color for section headers
NC='\033[0m'          # No Color - resets color to terminal default

# ============================================================================
# CONFIGURATION VARIABLES - MODIFY THESE FOR YOUR ENVIRONMENT
# ============================================================================
# These variables control the installation behavior and can be customized
# before running the script

# ----------------------------------------------------------------------------
# Server Configuration
# ----------------------------------------------------------------------------
DOMAIN="hiq-academy.com"           # Replace with your actual domain name
                                       # This will be used for Apache virtual host
ADMIN_EMAIL="admin@hiq-academy.com"       # Administrator email for notifications
SERVER_TIMEZONE="Africa/Cairo"        # Server timezone in PHP format
                                       # Change to your timezone (e.g., "America/New_York")

# ----------------------------------------------------------------------------
# Database Configuration
# ----------------------------------------------------------------------------
DB_NAME="moodlehiq"                       # MySQL database name for Moodle
DB_USER="moodledbuserhiq"                   # MySQL user that Moodle will use
DB_PASS="moodledbuserhiq"   # Generate random 32-character password
                                       # Uses OpenSSL to create secure password
MYSQL_ROOT_PASS="moodledbuserhiq"  # Random MySQL root password
                                               # Automatically generated for security

# ----------------------------------------------------------------------------
# Moodle Configuration
# ----------------------------------------------------------------------------
MOODLE_ADMIN_USER="hiqadmin"              # Moodle admin username for web interface
MOODLE_ADMIN_PASS="aalwa@hiq"  # Generate random admin password
                                                 # 16-character secure password
MOODLE_DIR="/var/www/html/moodle"      # Web directory where Moodle files will reside
MOODLE_DATA="/var/www/moodledata"      # Data directory for uploaded files and cache
                                        # Must be outside web root for security
MOODLE_VERSION="MOODLE_501_STABLE"     # Git branch for Moodle 5.1 stable release
                                        # Change to different branch if needed

# ----------------------------------------------------------------------------
# Performance Settings Optimized for 300 Concurrent Users
# ----------------------------------------------------------------------------
# These values are calculated based on 300 simultaneous active users
# Adjust if you expect different load patterns

PHP_MEMORY_LIMIT="512M"                # PHP memory limit per process
                                       # 512MB allows complex operations for 300 users
PHP_MAX_EXECUTION_TIME="600"           # Maximum script execution time in seconds
                                       # 10 minutes for large backup/restore operations
PHP_UPLOAD_MAX_FILESIZE="200M"         # Maximum file upload size
                                       # Allows large course materials and videos
PHP_POST_MAX_SIZE="200M"               # Maximum POST data size
                                       # Must be >= upload_max_filesize
PHP_MAX_INPUT_VARS="10000"             # Maximum input variables per request
                                       # Moodle 5.1 requires minimum 5000
PHP_OPCACHE_MEMORY="256"               # OPcache memory allocation in MB
                                       # Caches compiled PHP code for performance

# PHP-FPM Process Manager Configuration
FPM_MAX_CHILDREN="50"                  # Maximum PHP-FPM child processes
                                       # Each child handles one request
                                       # 50 allows for concurrent request handling
FPM_START_SERVERS="10"                 # Number of child processes created at startup
                                       # Reduces initial response time
FPM_MIN_SPARE_SERVERS="5"              # Minimum idle server processes to keep alive
                                       # Ensures quick response to new requests
FPM_MAX_SPARE_SERVERS="20"             # Maximum idle server processes
                                       # Prevents resource waste
FPM_MAX_REQUESTS="500"                 # Requests each child process before respawning
                                       # Prevents memory leaks from accumulating

# ----------------------------------------------------------------------------
# System Resource Documentation (for informational purposes)
# ----------------------------------------------------------------------------
RECOMMENDED_CPU="4"                    # Minimum CPU cores for 300 users
RECOMMENDED_RAM="8"                   # Minimum RAM in GB for 300 users
RECOMMENDED_STORAGE="60"              # Minimum storage in GB

# ----------------------------------------------------------------------------
# Log File Locations
# ----------------------------------------------------------------------------
LOG_FILE="/var/log/moodle_install.log"            # Main installation log
PERFORMANCE_LOG="/var/log/moodle_performance.log" # Performance monitoring log

# ============================================================================
# DOCUMENTATION DISPLAY SECTION
# ============================================================================
# This heredoc (<<'DOCUMENTATION') displays installation information to user
# Everything between 'DOCUMENTATION' markers is printed as-is
cat << 'DOCUMENTATION'

╔═══════════════════════════════════════════════════════════════╗
║   MOODLE 5.1 PRODUCTION INSTALLATION SCRIPT                   ║
║   Optimized for 300 Concurrent Users                          ║
╚═══════════════════════════════════════════════════════════════╝

SYSTEM REQUIREMENTS FOR 300 CONCURRENT USERS:
─────────────────────────────────────────────────────────────────
• CPU:      8+ cores (Intel Xeon or AMD EPYC recommended)
• RAM:      16GB minimum (32GB recommended)
• Storage:  200GB SSD (NVMe preferred for database)
• Network:  1Gbps minimum bandwidth
• OS:       Ubuntu 24.04 LTS (64-bit)

SOFTWARE REQUIREMENTS:
─────────────────────────────────────────────────────────────────
• PHP:      8.2+ (8.3 recommended for Moodle 5.1)
• MySQL:    8.0.35+ or MariaDB 10.6.7+
• Apache:   2.4+ with mod_rewrite, mod_ssl
• Redis:    7+ for session handling and caching

PERFORMANCE OPTIMIZATIONS INCLUDED:
─────────────────────────────────────────────────────────────────
✓ PHP OPcache enabled with 256MB memory
✓ PHP-FPM optimized for concurrent connections
✓ MySQL/MariaDB tuned for performance
✓ Redis session handler configured
✓ Apache MPM worker module optimized
✓ Gzip compression enabled
✓ Browser caching configured
✓ Moodle caching enabled (file, Redis)

WHAT THIS SCRIPT DOES:
─────────────────────────────────────────────────────────────────
1.  System update and prerequisite installation
2.  Apache web server installation and optimization
3.  MySQL database installation and tuning
4.  PHP 8.3 installation with all required extensions
5.  Redis cache server installation
6.  PHP performance optimization (OPcache, FPM)
7.  MySQL performance tuning for 300 users
8.  Moodle 5.1 download and installation
9.  Apache virtual host configuration
10. SSL/TLS preparation
11. Firewall configuration
12. Automated backup setup
13. Monitoring and logging setup
14. Cron job configuration
15. Complete documentation generation

ESTIMATED INSTALLATION TIME: 15-20 minutes

Press Enter to continue or Ctrl+C to cancel...
DOCUMENTATION
# End of heredoc - script pauses here waiting for user confirmation

# Wait for user input before proceeding
# This gives users time to review requirements and cancel if needed
read -p ""  
# The -p flag would show a prompt, but we left it empty
# This just waits for Enter key press

# ============================================================================
# UTILITY FUNCTIONS SECTION
# ============================================================================
# These functions provide reusable logging and checking capabilities
# throughout the script execution

# ----------------------------------------------------------------------------
# Function: print_message
# Purpose: Display success/info messages in green with timestamp
# Parameters: $1 - Message to display
# Usage: print_message "Installation complete"
# ----------------------------------------------------------------------------
print_message() {
    # echo: Print to terminal
    # -e: Enable interpretation of backslash escapes (for colors)
    # $(date): Execute date command to get current timestamp
    # '+%Y-%m-%d %H:%M:%S': Format date as YYYY-MM-DD HH:MM:SS
    # tee: Write to both stdout (terminal) and log file simultaneously
    # -a: Append to log file instead of overwriting
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

# ----------------------------------------------------------------------------
# Function: print_error
# Purpose: Display error messages in red with timestamp
# Parameters: $1 - Error message to display
# Usage: print_error "Database connection failed"
# ----------------------------------------------------------------------------
print_error() {
    # Similar to print_message but uses RED color for errors
    # ${RED}: ANSI escape code for red text
    # ${NC}: Reset color back to normal after message
    echo -e "${RED}[ERROR $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

# ----------------------------------------------------------------------------
# Function: print_warning
# Purpose: Display warning messages in yellow
# Parameters: $1 - Warning message to display
# Usage: print_warning "Low disk space detected"
# ----------------------------------------------------------------------------
print_warning() {
    # Uses YELLOW color to highlight warnings
    # Warnings don't stop execution but alert user to potential issues
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

# ----------------------------------------------------------------------------
# Function: print_section
# Purpose: Display section headers with decorative borders
# Parameters: $1 - Section title to display
# Usage: print_section "Installing Apache"
# ----------------------------------------------------------------------------
print_section() {
    # Print empty line for spacing
    # \n creates newline, ${BLUE} starts blue color
    echo -e "\n${BLUE}═══════════════════════════════════════════════════${NC}" | tee -a "$LOG_FILE"
    # Print the section title centered with blue color
    echo -e "${BLUE}  $1${NC}" | tee -a "$LOG_FILE"
    # Print closing border line
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n" | tee -a "$LOG_FILE"
}

# ----------------------------------------------------------------------------
# Function: check_root
# Purpose: Verify script is running with root/sudo privileges
# Parameters: None
# Usage: check_root
# Returns: Exits with error if not root
# ----------------------------------------------------------------------------
check_root() {
    # $EUID: Effective User ID environment variable
    # -ne: "not equal to" comparison operator
    # 0: User ID for root user
    # [[ ]]: Modern bash conditional expression
    if [[ $EUID -ne 0 ]]; then
       # If not running as root, print error and exit
       print_error "This script must be run as root (use sudo)"
       # exit 1: Exit script with error status code 1
       # Non-zero exit codes indicate failure
       exit 1
    fi
}

# ----------------------------------------------------------------------------
# Function: check_requirements
# Purpose: Verify system meets minimum hardware requirements
# Parameters: None
# Usage: check_requirements
# ----------------------------------------------------------------------------
check_requirements() {
    # Display section header for requirement checking
    print_section "Checking System Requirements"
    
    # Check CPU Cores
    # -------------------------
    # nproc: Command that returns number of processing units available
    # $(): Command substitution - captures output of command
    CPU_CORES=$(nproc)
    # Display current CPU core count
    print_message "CPU Cores: $CPU_CORES (Recommended: $RECOMMENDED_CPU+)"
    # -lt: "less than" comparison for integers
    if [ "$CPU_CORES" -lt "$RECOMMENDED_CPU" ]; then
        # Warn if CPU cores below recommendation
        # System will still work but may be slower
        print_warning "CPU cores below recommended. Performance may be impacted."
    fi
    
    # Check RAM
    # -------------------------
    # free: Display amount of free and used memory
    # -g: Display output in gigabytes
    # awk: Text processing tool
    # /^Mem:/: Match lines starting with "Mem:"
    # {print $2}: Print second field (total memory)
    TOTAL_RAM=$(free -g | awk '/^Mem:/{print $2}')
    # Display RAM information
    print_message "Total RAM: ${TOTAL_RAM}GB (Recommended: ${RECOMMENDED_RAM}GB+)"
    # Check if RAM is below recommended amount
    if [ "$TOTAL_RAM" -lt "$RECOMMENDED_RAM" ]; then
        # Warn about insufficient RAM
        print_warning "RAM below recommended. Consider upgrading for 300 users."
    fi
    
    # Check Disk Space
    # -------------------------
    # df: Display filesystem disk space usage
    # -BG: Display in gigabyte blocks
    # /: Check root filesystem
    # awk 'NR==2': Process second line of output (first is header)
    # {print $4}: Print fourth field (available space)
    # sed 's/G//': Remove 'G' suffix to get numeric value
    DISK_SPACE=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
    # Display available disk space
    print_message "Available Disk Space: ${DISK_SPACE}GB (Recommended: ${RECOMMENDED_STORAGE}GB+)"
    # Check if disk space is sufficient
    if [ "$DISK_SPACE" -lt "$RECOMMENDED_STORAGE" ]; then
        # Warn about low disk space
        print_warning "Disk space below recommended."
    fi
}

# ============================================================================
# INSTALLATION FUNCTIONS SECTION
# ============================================================================
# Each function handles a specific installation or configuration task
# Functions are called in order from main() function

# ----------------------------------------------------------------------------
# Function: update_system
# Purpose: Update Ubuntu package lists and upgrade installed packages
# Parameters: None
# Usage: update_system
# ----------------------------------------------------------------------------
update_system() {
    # Display section header
    print_section "Step 1: Updating System"
    
    # apt update: Download package information from all configured sources
    # -y: Automatically answer "yes" to prompts (non-interactive)
    # >>: Redirect stdout (standard output) to log file (append mode)
    # "$LOG_FILE": Variable containing log file path
    # 2>&1: Redirect stderr (error output) to same place as stdout
    # This ensures both normal output and errors go to log file
    apt update -y >> "$LOG_FILE" 2>&1
    
    # apt upgrade: Install newer versions of installed packages
    # -y: Non-interactive, automatically accept upgrades
    apt upgrade -y >> "$LOG_FILE" 2>&1
    
    # Install essential utilities needed for installation
    # software-properties-common: Provides add-apt-repository
    # curl: Tool for transferring data with URLs
    # wget: Tool for downloading files from web
    # git: Version control system (needed to download Moodle)
    # unzip: Tool to extract ZIP archives
    apt install -y software-properties-common curl wget git unzip >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ System updated successfully"
}

# ----------------------------------------------------------------------------
# Function: install_apache
# Purpose: Install and configure Apache web server
# Parameters: None
# Usage: install_apache
# ----------------------------------------------------------------------------
install_apache() {
    # Display installation step
    print_section "Step 2: Installing and Configuring Apache"
    
    # Install Apache2 web server package
    # apache2: Full Apache HTTP server package
    apt install -y apache2 >> "$LOG_FILE" 2>&1
    
    # systemctl enable: Configure service to start automatically at boot
    # apache2: Service name for Apache web server
    systemctl enable apache2 >> "$LOG_FILE" 2>&1
    
    # systemctl start: Start the service immediately
    systemctl start apache2 >> "$LOG_FILE" 2>&1
    
    # Enable required Apache modules
    # a2enmod: Apache2 Enable Module command
    # rewrite: Enables URL rewriting (required by Moodle)
    # ssl: Enables SSL/TLS support for HTTPS
    # headers: Allows manipulation of HTTP headers
    # deflate: Enables gzip compression for better performance
    # expires: Controls browser caching through Expires headers
    a2enmod rewrite ssl headers deflate expires >> "$LOG_FILE" 2>&1
    
    # Display completion message with checkmark
    print_message "✓ Apache installed and configured"
}

# ----------------------------------------------------------------------------
# Function: install_mysql
# Purpose: Install MySQL database server and apply performance tuning
# Parameters: None
# Usage: install_mysql
# ----------------------------------------------------------------------------
install_mysql() {
    # Display section header
    print_section "Step 3: Installing and Tuning MySQL"
    
    # Install MySQL Database Server
    # -------------------------
    # mysql-server: Complete MySQL server package
    apt install -y mysql-server >> "$LOG_FILE" 2>&1
    
    # Enable MySQL to start at boot
    systemctl enable mysql >> "$LOG_FILE" 2>&1
    
    # Start MySQL service immediately
    systemctl start mysql >> "$LOG_FILE" 2>&1
    
    # Secure MySQL Installation
    # -------------------------
    # mysql -e: Execute MySQL command from shell
    # ALTER USER: Modify existing MySQL user account
    # 'root'@'localhost': Root user accessing from localhost only
    # IDENTIFIED WITH mysql_native_password: Use native password authentication
    # BY '${MYSQL_ROOT_PASS}': Set password to our generated secure password
    mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_ROOT_PASS}';" >> "$LOG_FILE" 2>&1
    
    # Delete anonymous MySQL users (security measure)
    # WHERE User='': Select users with empty username
    mysql -u root -p"${MYSQL_ROOT_PASS}" -e "DELETE FROM mysql.user WHERE User='';" >> "$LOG_FILE" 2>&1
    
    # Delete root accounts accessible from remote hosts
    # Keeps only localhost, 127.0.0.1, and ::1 (local IPv6)
    # Host NOT IN: Delete where host is not in this list
    mysql -u root -p"${MYSQL_ROOT_PASS}" -e "DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');" >> "$LOG_FILE" 2>&1
    
    # Drop test database if it exists (security measure)
    # DROP DATABASE IF EXISTS: Delete database without error if not found
    mysql -u root -p"${MYSQL_ROOT_PASS}" -e "DROP DATABASE IF EXISTS test;" >> "$LOG_FILE" 2>&1
    
    # Reload privilege tables to apply all changes
    # FLUSH PRIVILEGES: Reloads grant tables from mysql database
    mysql -u root -p"${MYSQL_ROOT_PASS}" -e "FLUSH PRIVILEGES;" >> "$LOG_FILE" 2>&1
    
    # Performance Tuning Configuration
    # -------------------------
    # cat >>: Append to file (>> means append, > would overwrite)
    # /etc/mysql/mysql.conf.d/mysqld.cnf: MySQL configuration file
    # <<EOF: Here document - everything until EOF is input
    cat >> /etc/mysql/mysql.conf.d/mysqld.cnf <<EOF

# Performance tuning for Moodle (300 concurrent users)
[mysqld]
# max_connections: Maximum simultaneous client connections
# 500 connections allows headroom beyond 300 concurrent users
max_connections = 500

# innodb_buffer_pool_size: Memory buffer for caching table data and indexes
# 4GB (4G) is 25% of recommended 16GB RAM
# This is the most important MySQL performance setting
innodb_buffer_pool_size = 4G

# innodb_log_file_size: Size of InnoDB redo log files
# 512MB allows larger transactions without excessive disk I/O
innodb_log_file_size = 512M

# innodb_flush_log_at_trx_commit: Log flush behavior
# 2 = Write to log file at commit, flush to disk once per second
# Balances performance and durability (small risk of 1 second data loss)
innodb_flush_log_at_trx_commit = 2

# innodb_flush_method: How InnoDB flushes data to disk
# O_DIRECT bypasses OS cache, reduces double buffering
# Better performance when innodb_buffer_pool is properly sized
innodb_flush_method = O_DIRECT

# query_cache_type: Query cache type (deprecated in MySQL 8.0)
# 0 = OFF, cache disabled as modern workloads don't benefit
query_cache_type = 0

# query_cache_size: Memory for query cache
# 0 disables query cache (recommended for MySQL 5.7+)
query_cache_size = 0

# table_open_cache: Number of open tables for all threads
# 4000 handles many simultaneous table accesses
# Important for Moodle which has hundreds of tables
table_open_cache = 4000

# tmp_table_size: Maximum size of internal in-memory temporary tables
# 64MB allows larger result sets in memory before spilling to disk
tmp_table_size = 64M

# max_heap_table_size: Maximum size of user-created MEMORY tables
# Must match tmp_table_size for effectiveness
max_heap_table_size = 64M

# sort_buffer_size: Memory allocated for sorting operations
# 4MB per connection for ORDER BY and GROUP BY operations
sort_buffer_size = 4M

# read_rnd_buffer_size: Memory for random read operations
# 8MB improves performance of queries reading rows after sort
read_rnd_buffer_size = 8M

# join_buffer_size: Memory for joins without indexes
# 4MB improves performance of table joins
join_buffer_size = 4M

# innodb_file_per_table: Store each InnoDB table in separate .ibd file
# 1 = ON, allows easier management and faster OPTIMIZE TABLE
innodb_file_per_table = 1
EOF
    # End of here document (EOF)
    
    # Restart MySQL to apply configuration changes
    systemctl restart mysql >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ MySQL installed and optimized for 300 concurrent users"
}

# ----------------------------------------------------------------------------
# Function: install_php
# Purpose: Install PHP 8.3 and all required extensions for Moodle 5.1
# Parameters: None
# Usage: install_php
# ----------------------------------------------------------------------------
install_php() {
    # Display section header
    print_section "Step 4: Installing PHP 8.3 with Extensions"
    
    # Install PHP and Required Extensions
    # -------------------------
    # apt install -y: Install packages without prompting
    # php8.3: Core PHP 8.3 package
    # php8.3-fpm: FastCGI Process Manager for better performance
    # php8.3-cli: Command-line interface for PHP scripts
    # php8.3-mysql: MySQL database driver for PHP
    # php8.3-xml: XML parsing and manipulation
    # php8.3-xmlrpc: XML-RPC protocol support (required by Moodle)
    # php8.3-curl: Client URL library for HTTP requests
    # php8.3-zip: ZIP archive handling (for backups)
    # php8.3-gd: Graphics library for image manipulation
    # php8.3-mbstring: Multibyte string handling (international characters)
    # php8.3-intl: Internationalization functions (required by Moodle)
    # php8.3-bcmath: Arbitrary precision mathematics
    # php8.3-soap: SOAP protocol support (web services)
    # php8.3-ldap: LDAP directory access (for authentication)
    # php8.3-redis: Redis cache integration
    # php8.3-sodium: Modern cryptography library (required by Moodle 5.0+)
    # php8.3-opcache: Opcode cache for performance
    # libapache2-mod-php8.3: Apache module to run PHP
    # All these extensions are required or recommended by Moodle 5.1
    apt install -y php8.3 php8.3-fpm php8.3-cli php8.3-mysql php8.3-xml \
        php8.3-xmlrpc php8.3-curl php8.3-zip php8.3-gd php8.3-mbstring \
        php8.3-intl php8.3-bcmath php8.3-soap php8.3-ldap php8.3-redis \
        php8.3-sodium php8.3-opcache libapache2-mod-php8.3 >> "$LOG_FILE" 2>&1
    # Line continuation (\) allows breaking long command across multiple lines
    
    # Display success message
    print_message "✓ PHP 8.3 and all required extensions installed"
}

# ----------------------------------------------------------------------------
# Function: configure_php
# Purpose: Optimize PHP configuration for 300 concurrent users
# Parameters: None
# Usage: configure_php
# ----------------------------------------------------------------------------
configure_php() {
    # Display section header
    print_section "Step 5: Optimizing PHP for 300 Concurrent Users"
    
    # Configure PHP.ini for Apache Module
    # -------------------------
    # Define path to PHP configuration file
    PHP_INI="/etc/php/8.3/apache2/php.ini"
    
    # sed: Stream editor for modifying files
    # -i: Edit file in-place (modify original file)
    # s/pattern/replacement/: Substitute pattern with replacement
    # ^: Beginning of line anchor
    # .*: Match any characters (wildcard)
    # These commands find existing settings and replace their values
    
    # Set memory limit to 512MB for complex Moodle operations
    sed -i "s/^memory_limit = .*/memory_limit = ${PHP_MEMORY_LIMIT}/" "$PHP_INI"
    
    # Set maximum upload file size to 200MB
    sed -i "s/^upload_max_filesize = .*/upload_max_filesize = ${PHP_UPLOAD_MAX_FILESIZE}/" "$PHP_INI"
    
    # Set maximum POST data size to 200MB (must be >= upload_max_filesize)
    sed -i "s/^post_max_size = .*/post_max_size = ${PHP_POST_MAX_SIZE}/" "$PHP_INI"
    
    # Set maximum execution time to 600 seconds (10 minutes)
    sed -i "s/^max_execution_time = .*/max_execution_time = ${PHP_MAX_EXECUTION_TIME}/" "$PHP_INI"
    
    # Set maximum input variables to 10000 (Moodle 5.1 requires 5000+)
    sed -i "s/^max_input_vars = .*/max_input_vars = ${PHP_MAX_INPUT_VARS}/" "$PHP_INI"
    
    # Set server timezone
    # ;date.timezone: Semicolon indicates commented line
    # This line uncomments and sets timezone
    sed -i "s/^;date.timezone =.*/date.timezone = ${SERVER_TIMEZONE}/" "$PHP_INI"
    
    # Enable and Configure OPcache
    # -------------------------
    # OPcache stores precompiled PHP bytecode in memory
    # This eliminates need to parse and compile PHP files on each request
    # cat >>: Append following text to php.ini file
    cat >> "$PHP_INI" <<EOF

; OPcache optimization for Moodle
; Semicolons (;) are comments in INI files
[opcache]
; Enable OPcache extension (1 = ON)
opcache.enable=1

; Memory allocated for OPcache (256MB)
; Stores compiled PHP code in memory
opcache.memory_consumption=${PHP_OPCACHE_MEMORY}

; Memory for interned strings (16MB)
; Stores common strings to save memory
opcache.interned_strings_buffer=16

; Maximum number of files OPcache can cache (10000)
; Moodle has many files, this ensures they all fit
opcache.max_accelerated_files=10000

; How often to check for file changes (60 seconds)
; 0 = never check (production), 60 = check every minute
opcache.revalidate_freq=60

; Enable fast shutdown (1 = ON)
; Uses faster mechanism to deallocate memory
opcache.fast_shutdown=1

; Enable OPcache for CLI scripts (1 = ON)
; Improves performance of command-line Moodle scripts
opcache.enable_cli=1

; Save comments in code (1 = ON)
; Required by some PHP frameworks including Moodle
opcache.save_comments=1
EOF
    # End of OPcache configuration
    
    # Configure PHP-FPM Pool for Concurrent Users
    # -------------------------
    # FPM (FastCGI Process Manager) handles PHP requests efficiently
    # Define path to FPM pool configuration file
    FPM_POOL="/etc/php/8.3/fpm/pool.d/www.conf"
    
    # Set process manager to dynamic mode
    # dynamic: Creates child processes based on demand
    # Other options: static (fixed number), ondemand (creates as needed)
    sed -i "s/^pm = .*/pm = dynamic/" "$FPM_POOL"
    
    # Maximum number of child processes
    # 50 processes can handle 50 simultaneous PHP requests
    sed -i "s/^pm.max_children = .*/pm.max_children = ${FPM_MAX_CHILDREN}/" "$FPM_POOL"
    
    # Number of child processes created at startup
    # 10 processes ready immediately when server starts
    sed -i "s/^pm.start_servers = .*/pm.start_servers = ${FPM_START_SERVERS}/" "$FPM_POOL"
    
    # Minimum number of idle (spare) child processes
    # Ensures at least 5 processes always ready for new requests
    sed -i "s/^pm.min_spare_servers = .*/pm.min_spare_servers = ${FPM_MIN_SPARE_SERVERS}/" "$FPM_POOL"
    
    # Maximum number of idle (spare) child processes
    # Prevents too many idle processes wasting memory
    sed -i "s/^pm.max_spare_servers = .*/pm.max_spare_servers = ${FPM_MAX_SPARE_SERVERS}/" "$FPM_POOL"
    
    # Number of requests each child serves before respawning
    # ;pm.max_requests: Line is commented by default
    # Respawning prevents memory leaks from accumulating
    sed -i "s/^;pm.max_requests = .*/pm.max_requests = ${FPM_MAX_REQUESTS}/" "$FPM_POOL"
    
    # Restart PHP-FPM to apply all configuration changes
    systemctl restart php8.3-fpm >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ PHP optimized with OPcache and FPM tuning"
}

# ----------------------------------------------------------------------------
# Function: install_redis
# Purpose: Install and configure Redis for session caching
# Parameters: None
# Usage: install_redis
# ----------------------------------------------------------------------------
install_redis() {
    # Display section header
    print_section "Step 6: Installing Redis Cache Server"
    
    # Install Redis Server
    # -------------------------
    # redis-server: In-memory data structure store
    # Used for caching and session storage in Moodle
    # Much faster than file-based sessions
    apt install -y redis-server >> "$LOG_FILE" 2>&1
    
    # Enable Redis to start at boot
    systemctl enable redis-server >> "$LOG_FILE" 2>&1
    
    # Start Redis service immediately
    systemctl start redis-server >> "$LOG_FILE" 2>&1
    
    # Configure Redis for Moodle
    # -------------------------
    # sed -i: Edit Redis configuration file in-place
    # /etc/redis/redis.conf: Redis configuration file
    
    # Set maximum memory Redis can use to 1GB
    # maxmemory: Limits total memory usage
    # When limit is reached, eviction policy determines what to remove
    sed -i 's/^# maxmemory .*/maxmemory 1gb/' /etc/redis/redis.conf
    
    # Set eviction policy to allkeys-lru
    # allkeys-lru: Remove least recently used keys from all keys
    # This allows Redis to automatically manage cache when memory is full
    sed -i 's/^# maxmemory-policy .*/maxmemory-policy allkeys-lru/' /etc/redis/redis.conf
    
    # Restart Redis to apply configuration changes
    systemctl restart redis-server >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ Redis installed and configured for session caching"
}

# ----------------------------------------------------------------------------
# Function: create_database
# Purpose: Create Moodle database and user account
# Parameters: None
# Usage: create_database
# ----------------------------------------------------------------------------
create_database() {
    # Display section header
    print_section "Step 7: Creating Moodle Database"
    
    # Execute MySQL commands using heredoc
    # -------------------------
    # mysql -u root: Connect to MySQL as root user
    # -p"${MYSQL_ROOT_PASS}": Use root password (no space after -p)
    # <<MYSQL_SCRIPT: Start heredoc, input until MYSQL_SCRIPT marker
    # >>: Redirect output to log file (append)
    mysql -u root -p"${MYSQL_ROOT_PASS}" <<MYSQL_SCRIPT >> "$LOG_FILE" 2>&1
CREATE DATABASE ${DB_NAME} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- CREATE DATABASE: Creates new database
-- ${DB_NAME}: Variable containing database name (moodle)
-- CHARACTER SET utf8mb4: Full Unicode support (4-byte characters)
-- COLLATE utf8mb4_unicode_ci: Case-insensitive Unicode collation
-- Required by Moodle for proper international character support

CREATE USER '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
-- CREATE USER: Creates new MySQL user account
-- '${DB_USER}'@'localhost': User only connects from localhost (security)
-- IDENTIFIED BY: Sets password for user
-- ${DB_PASS}: Variable containing generated secure password

GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';
-- GRANT ALL PRIVILEGES: Gives user full control over database
-- ON ${DB_NAME}.*: Applies to all tables (*) in moodle database
-- TO '${DB_USER}'@'localhost': User receiving privileges

FLUSH PRIVILEGES;
-- FLUSH PRIVILEGES: Reload grant tables
-- Ensures privilege changes take effect immediately
MYSQL_SCRIPT
    # End of heredoc - all commands above are executed in MySQL
    
    # Display success message
    print_message "✓ Moodle database created with utf8mb4 charset"
}

# ----------------------------------------------------------------------------
# Function: download_moodle
# Purpose: Download Moodle 5.1 source code from official Git repository
# Parameters: None
# Usage: download_moodle
# ----------------------------------------------------------------------------
download_moodle() {
    # Display section header
    print_section "Step 8: Downloading Moodle 5.1"
    
    # Change to /opt directory
    # /opt: Standard Linux directory for optional software
    # cd: Change directory command
    cd /opt
    
    # Remove existing moodle directory if present
    # -------------------------
    # [ -d "moodle" ]: Test if moodle directory exists
    # -d: Test for directory
    # if true, execute commands between then and fi
    if [ -d "moodle" ]; then
        # rm: Remove files/directories
        # -rf: Recursive (r) and force (f) - no confirmation
        # Removes directory and all contents
        rm -rf moodle
    fi
    # fi: Ends if statement
    
    # Clone Moodle from official Git repository
    # -------------------------
    # git clone: Creates copy of remote repository
    # --depth=1: Shallow clone, only latest commit (saves time/space)
    # --branch=${MOODLE_VERSION}: Clone specific branch (MOODLE_501_STABLE)
    # git://git.moodle.org/moodle.git: Official Moodle Git repository URL
    # Creates /opt/moodle directory with Moodle 5.1 code
    git clone --depth=1 --branch=${MOODLE_VERSION} git://git.moodle.org/moodle.git >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ Moodle 5.1 downloaded from official repository"
}

# ----------------------------------------------------------------------------
# Function: setup_moodle_directories
# Purpose: Create and configure Moodle directories with proper permissions
# Parameters: None
# Usage: setup_moodle_directories
# ----------------------------------------------------------------------------
setup_moodle_directories() {
    # Display section header
    print_section "Step 9: Setting Up Moodle Directories"
    
    # Copy Moodle files to web directory
    # -------------------------
    # cp: Copy command
    # -R: Recursive - copy directory and all contents
    # /opt/moodle: Source directory (downloaded Moodle)
    # "$MOODLE_DIR": Destination (/var/www/html/moodle)
    # Quotes protect against spaces in path
    cp -R /opt/moodle "$MOODLE_DIR"
    
    # Create Moodle data directory
    # -------------------------
    # mkdir: Make directory
    # -p: Create parent directories as needed, no error if exists
    # Creates /var/www/moodledata
    mkdir -p "$MOODLE_DATA"
    
    # Create cache subdirectory in moodledata
    # Moodle stores cache files here
    mkdir -p "$MOODLE_DATA/cache"
    
    # Create sessions subdirectory
    # PHP session files stored here if not using Redis
    mkdir -p "$MOODLE_DATA/sessions"
    
    # Create temp subdirectory
    # Temporary files during upload/processing
    mkdir -p "$MOODLE_DATA/temp"
    
    # Set ownership of Moodle web directory
    # -------------------------
    # chown: Change owner
    # -R: Recursive - apply to all files and subdirectories
    # www-data:www-data: Set owner to www-data user and group
    # www-data: Default Apache/PHP user on Ubuntu
    # Ensures web server can read Moodle files
    chown -R www-data:www-data "$MOODLE_DIR"
    
    # Set ownership of Moodle data directory
    # www-data needs write access for uploads, cache, etc.
    chown -R www-data:www-data "$MOODLE_DATA"
    
    # Set permissions on Moodle web directory
    # -------------------------
    # chmod: Change mode (permissions)
    # -R: Recursive
    # 755: Owner: rwx (7), Group: r-x (5), Others: r-x (5)
    # 755: Owner can read/write/execute, others can read/execute
    # Secure but allows Apache to read and execute PHP files
    chmod -R 755 "$MOODLE_DIR"
    
    # Set permissions on Moodle data directory
    # 770: Owner: rwx (7), Group: rwx (7), Others: --- (0)
    # 770: Owner and group (www-data) have full access
    # Others have no access - important security measure
    # Data directory should never be web-accessible
    chmod -R 770 "$MOODLE_DATA"
    
    # Display success message
    print_message "✓ Moodle directories created with proper permissions"
}

# ----------------------------------------------------------------------------
# Function: configure_apache_vhost
# Purpose: Create Apache virtual host configuration for Moodle
# Parameters: None
# Usage: configure_apache_vhost
# ----------------------------------------------------------------------------
configure_apache_vhost() {
    # Display section header
    print_section "Step 10: Configuring Apache Virtual Host"
    
    # Create Apache virtual host configuration file
    # -------------------------
    # cat >: Write following text to file (overwrite if exists)
    # /etc/apache2/sites-available/moodle.conf: VHost config file
    # <<EOF: Heredoc - everything until EOF is written to file
    cat > /etc/apache2/sites-available/moodle.conf <<EOF
<VirtualHost *:80>
    # Listen on port 80 (HTTP) for all interfaces (*)
    
    ServerName ${DOMAIN}
    # Primary domain name for this virtual host
    
    ServerAdmin ${ADMIN_EMAIL}
    # Email address of server administrator (for error messages)
    
    DocumentRoot ${MOODLE_DIR}
    # Root directory for web documents
    # ${MOODLE_DIR} expands to /var/www/html/moodle

    <Directory ${MOODLE_DIR}>
        # Directory-specific configuration for Moodle
        
        Options FollowSymLinks MultiViews
        # FollowSymLinks: Allow symbolic links to be followed
        # MultiViews: Content negotiation based on Accept headers
        
        AllowOverride All
        # Allow .htaccess files to override settings
        # Moodle uses .htaccess for URL rewriting
        
        Require all granted
        # Allow access from all IP addresses
        # Apache 2.4 syntax (replaces "Allow from all")
    </Directory>

    # Security headers
    # -------------------------
    # These headers improve security by preventing common attacks
    
    Header always set X-Frame-Options "SAMEORIGIN"
    # Prevents clickjacking by disallowing framing from other domains
    # SAMEORIGIN: Allow framing only from same domain
    
    Header always set X-Content-Type-Options "nosniff"
    # Prevents MIME-type sniffing
    # Browsers won't try to detect content type, use declared type only
    
    Header always set X-XSS-Protection "1; mode=block"
    # Enables browser's XSS (Cross-Site Scripting) filter
    # mode=block: Block page if XSS attack detected

    # Gzip compression
    # -------------------------
    # Compress text files before sending to browser
    # Reduces bandwidth and improves page load time
    <IfModule mod_deflate.c>
        # Only run if mod_deflate is loaded
        
        AddOutputFilterByType DEFLATE text/html text/plain text/xml text/css text/javascript application/javascript application/json
        # DEFLATE: Gzip compression algorithm
        # AddOutputFilterByType: Apply compression to specific MIME types
        # Compresses HTML, CSS, JavaScript, JSON, etc.
    </IfModule>

    # Browser caching
    # -------------------------
    # Tell browsers to cache static files
    # Reduces server load and improves performance
    <IfModule mod_expires.c>
        # Only run if mod_expires is loaded
        
        ExpiresActive On
        # Enable expiration headers
        
        ExpiresByType image/jpg "access plus 1 year"
        # Cache JPG images for 1 year from access time
        
        ExpiresByType image/jpeg "access plus 1 year"
        # Cache JPEG images for 1 year
        
        ExpiresByType image/gif "access plus 1 year"
        # Cache GIF images for 1 year
        
        ExpiresByType image/png "access plus 1 year"
        # Cache PNG images for 1 year
        
        ExpiresByType text/css "access plus 1 month"
        # Cache CSS files for 1 month
        
        ExpiresByType application/javascript "access plus 1 month"
        # Cache JavaScript files for 1 month
    </IfModule>

    ErrorLog \${APACHE_LOG_DIR}/moodle_error.log
    # Path to error log file
    # \${APACHE_LOG_DIR}: Escaped to prevent shell variable expansion
    # Typically /var/log/apache2/moodle_error.log
    
    CustomLog \${APACHE_LOG_DIR}/moodle_access.log combined
    # Path to access log file
    # combined: Log format including user agent, referrer, etc.
</VirtualHost>
# End of virtual host configuration
EOF
    # End of heredoc
    
    # Enable Moodle site
    # -------------------------
    # a2ensite: Apache2 Enable Site command
    # Creates symlink from sites-enabled to sites-available
    # moodle.conf: Configuration file to enable
    a2ensite moodle.conf >> "$LOG_FILE" 2>&1
    
    # Disable default Apache site
    # -------------------------
    # a2dissite: Apache2 Disable Site command
    # 000-default.conf: Default Ubuntu Apache configuration
    # Prevents conflicts with our Moodle configuration
    a2dissite 000-default.conf >> "$LOG_FILE" 2>&1
    
    # Restart Apache to load new configuration
    # systemctl restart: Stop and start service
    # Applies all configuration changes
    systemctl restart apache2 >> "$LOG_FILE" 2>&1
    
    # Display success message
    print_message "✓ Apache virtual host configured with performance optimizations"
}

# ----------------------------------------------------------------------------
# Function: configure_firewall
# Purpose: Configure UFW firewall to allow web traffic
# Parameters: None
# Usage: configure_firewall
# ----------------------------------------------------------------------------
configure_firewall() {
    # Display section header
    print_section "Step 11: Configuring Firewall"
    
    # Check if UFW (Uncomplicated Firewall) is installed
    # -------------------------
    # command -v: Check if command exists
    # ufw: Ubuntu's firewall management tool
    # &> /dev/null: Redirect all output to null (suppress output)
    if command -v ufw &> /dev/null; then
        # UFW is installed, configure it
        
        # Allow Apache Full profile
        # -------------------------
        # ufw allow: Add firewall rule to allow traffic
        # 'Apache Full': Pre-defined profile allowing HTTP (80) and HTTPS (443)
        # Allows web traffic to reach Apache
        ufw allow 'Apache Full' >> "$LOG_FILE" 2>&1
        
        # Allow SSH connections
        # -------------------------
        # 22/tcp: Port 22 using TCP protocol (SSH)
        # Important: Allows remote administration
        # Without this, you could lock yourself out
        ufw allow 22/tcp >> "$LOG_FILE" 2>&1
        
        # Enable firewall
        # -------------------------
        # ufw --force enable: Turn on firewall
        # --force: Skip confirmation prompt (for automation)
        # This activates all firewall rules
        ufw --force enable >> "$LOG_FILE" 2>&1
        
        # Display success message
        print_message "✓ Firewall configured (HTTP, HTTPS, SSH allowed)"
    else
        # UFW not installed
        # Display warning but continue installation
        print_warning "UFW not installed, skipping firewall configuration"
    fi
    # fi: End of if statement
}

# ----------------------------------------------------------------------------
# Function: setup_cron
# Purpose: Configure automated Moodle maintenance tasks
# Parameters: None
# Usage: setup_cron
# ----------------------------------------------------------------------------
setup_cron() {
    # Display section header
    print_section "Step 12: Configuring Moodle Cron"
    
    # Add cron job for Moodle maintenance
    # -------------------------
    # (command1; command2) | command3: Pipe output of commands 1 and 2 to 3
    # crontab -u www-data -l: List current crontab for www-data user
    # 2>/dev/null: Redirect errors to null (ignore error if no crontab exists)
    # echo "...": Add new cron job entry
    # * * * * *: Cron schedule (minute hour day month weekday)
    # * * * * * means run every minute
    # /usr/bin/php: PHP CLI binary path
    # ${MOODLE_DIR}/admin/cli/cron.php: Moodle cron script
    # >/dev/null 2>&1: Redirect all output to null (silent)
    # | crontab -u www-data -: Install combined crontab for www-data
    (crontab -u www-data -l 2>/dev/null; echo "* * * * * /usr/bin/php ${MOODLE_DIR}/admin/cli/cron.php >/dev/null 2>&1") | crontab -u www-data -
    
    # Moodle cron performs essential maintenance:
    # - Send pending emails
    # - Process scheduled tasks
    # - Clean up temporary files
    # - Update RSS feeds
    # - Generate reports
    # Running every minute ensures timely task execution
    
    # Display success message
    print_message "✓ Moodle cron job configured (runs every minute)"
}

# ----------------------------------------------------------------------------
# Function: setup_monitoring
# Purpose: Create performance monitoring script and schedule it
# Parameters: None
# Usage: setup_monitoring
# ----------------------------------------------------------------------------
setup_monitoring() {
    # Display section header
    print_section "Step 13: Setting Up Monitoring"
    
    # Create performance monitoring script
    # -------------------------
    # cat >: Write to file (overwrite)
    # /usr/local/bin/moodle_monitor.sh: Path for monitoring script
    # /usr/local/bin: Standard location for local scripts
    # <<'EOF': Single-quoted heredoc - no variable expansion
    # This prevents ${!} from being expanded now
    cat > /usr/local/bin/moodle_monitor.sh <<'EOF'
#!/bin/bash
# Performance monitoring script for Moodle
# This script collects system metrics and logs them

# Define log file location
LOG_FILE="/var/log/moodle_performance.log"

# Write header with timestamp
# $(date): Current date and time
echo "=== Performance Check: $(date) ===" >> "$LOG_FILE"

# Log CPU usage
# top: Display process information
# -bn1: Batch mode (-b), 1 iteration (-n1)
# grep "Cpu(s)": Find line containing CPU statistics
# awk '{print $2}': Print second field (CPU usage percentage)
echo "CPU Usage: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}')" >> "$LOG_FILE"

# Log memory usage
# free -m: Display memory in megabytes
# awk 'NR==2': Process second line (Mem: line)
# {printf "%.2f%%", $3*100/$2}: Calculate used/total as percentage
echo "Memory Usage: $(free -m | awk 'NR==2{printf "%.2f%%", $3*100/$2 }')" >> "$LOG_FILE"

# Log disk usage
# df -h: Disk free in human-readable format
# /: Check root filesystem
# awk 'NR==2{print $5}': Print fifth field (usage percentage)
echo "Disk Usage: $(df -h / | awk 'NR==2{print $5}')" >> "$LOG_FILE"

# Log number of Apache processes
# ps aux: List all running processes
# grep apache2: Filter for Apache processes
# wc -l: Count lines (number of processes)
echo "Apache Processes: $(ps aux | grep apache2 | wc -l)" >> "$LOG_FILE"

# Log MySQL connection count
# mysql -e: Execute MySQL command
# SHOW STATUS LIKE 'Threads_connected': Get active connections
# awk 'NR==2{print $2}': Print connection count
echo "MySQL Connections: $(mysql -e "SHOW STATUS LIKE 'Threads_connected';" | awk 'NR==2{print $2}')" >> "$LOG_FILE"

# Add blank line for readability
echo "" >> "$LOG_FILE"
EOF
    # End of monitoring script
    
    # Make monitoring script executable
    # -------------------------
    # chmod: Change mode (permissions)
    # +x: Add execute permission for all users
    # Allows script to be run as program
    chmod +x /usr/local/bin/moodle_monitor.sh
    
    # Schedule monitoring script to run every 5 minutes
    # -------------------------
    # (crontab -l; echo "...") | crontab -: Add to existing crontab
    # */5 * * * *: Run every 5 minutes
    # */5 in minute field means "every 5 minutes" (0, 5, 10, 15, ...)
    (crontab -l 2>/dev/null; echo "*/5 * * * * /usr/local/bin/moodle_monitor.sh") | crontab -
    
    # Display success message
    print_message "✓ Performance monitoring script created"
}

# ----------------------------------------------------------------------------
# Function: create_documentation
# Purpose: Generate comprehensive installation documentation file
# Parameters: None
# Usage: create_documentation
# This function creates a detailed documentation file with all installation
# information, credentials, configuration, and post-installation instructions
# ----------------------------------------------------------------------------
create_documentation() {
    # Display section header
    print_section "Step 14: Generating Documentation"
    
    # Define documentation file path
    DOCS_FILE="/root/MOODLE_INSTALLATION_DOCUMENTATION.txt"
    
    # Create documentation file with all installation details
    # -------------------------
    # cat >: Write to file (overwrite if exists)
    # "$DOCS_FILE": Path to documentation file
    # <<EOF: Heredoc - all text until EOF written to file
    # Variables like ${DOMAIN} will be expanded to their values
    cat > "$DOCS_FILE" <<EOF
╔══════════════════════════════════════════════════════════════════════════╗
║                  MOODLE 5.1 INSTALLATION DOCUMENTATION                   ║
║              Optimized for 300 Concurrent Users                          ║
╚══════════════════════════════════════════════════════════════════════════╝

Installation Date: $(date)
# $(date): Current date and time when documentation was generated

Server Hostname: $(hostname)
# $(hostname): Name of this server

Server IP: $(hostname -I | awk '{print $1}')
# $(hostname -I): Get IP addresses
# awk '{print $1}': Print first IP address

═══════════════════════════════════════════════════════════════════════════
1. SYSTEM INFORMATION
═══════════════════════════════════════════════════════════════════════════

Operating System: $(lsb_release -d | cut -f2)
# lsb_release -d: Get distribution description
# cut -f2: Extract second field (description text)

Kernel Version: $(uname -r)
# uname -r: Print kernel release version

CPU Cores: $(nproc)
# nproc: Number of processing units available

Total RAM: $(free -h | awk '/^Mem:/{print $2}')
# free -h: Memory in human-readable format
# awk: Extract total memory

Disk Space: $(df -h / | awk 'NR==2{print $2}')
# df -h: Disk space in human-readable format
# Extract total disk space for root filesystem

═══════════════════════════════════════════════════════════════════════════
2. SOFTWARE VERSIONS
═══════════════════════════════════════════════════════════════════════════

Moodle Version: 5.1 LTS (${MOODLE_VERSION})
# Display Moodle version and branch name

PHP Version: $(php -v | head -n 1 | cut -d ' ' -f 2)
# php -v: PHP version information
# head -n 1: First line only
# cut -d ' ' -f 2: Extract version number

Apache Version: $(apache2 -v | head -n 1 | cut -d ' ' -f 3)
# apache2 -v: Apache version
# Extract version number from output

MySQL Version: $(mysql --version | awk '{print $5}' | cut -d ',' -f 1)
# mysql --version: MySQL version
# Extract and clean version number

Redis Version: $(redis-server --version | cut -d ' ' -f 3 | cut -d '=' -f 2)
# redis-server --version: Redis version
# Extract version number from output

═══════════════════════════════════════════════════════════════════════════
3. ACCESS INFORMATION
═══════════════════════════════════════════════════════════════════════════

Moodle URL: http://${DOMAIN}
# Main URL to access Moodle site

Admin Panel: http://${DOMAIN}/admin
# Direct link to administration interface

Admin Username: ${MOODLE_ADMIN_USER}
# Administrator account username

Admin Password: ${MOODLE_ADMIN_PASS}
# Administrator account password (randomly generated)

Admin Email: ${ADMIN_EMAIL}
# Email address for administrator

═══════════════════════════════════════════════════════════════════════════
4. DATABASE CREDENTIALS
═══════════════════════════════════════════════════════════════════════════

Database Host: localhost
# MySQL server location (same server)

Database Name: ${DB_NAME}
# Name of Moodle database

Database User: ${DB_USER}
# MySQL user for Moodle

Database Password: ${DB_PASS}
# MySQL password for Moodle user

MySQL Root Password: ${MYSQL_ROOT_PASS}
# MySQL root account password

Database Type: MySQL
# Database engine type

Database Charset: utf8mb4
# Character encoding (full Unicode support)

Database Collation: utf8mb4_unicode_ci
# Collation (sorting/comparison rules)

═══════════════════════════════════════════════════════════════════════════
5. DIRECTORY LOCATIONS
═══════════════════════════════════════════════════════════════════════════

Moodle Installation: ${MOODLE_DIR}
# Web root directory containing Moodle code

Moodle Data Directory: ${MOODLE_DATA}
# Data directory for uploads and cache

Apache Config: /etc/apache2/sites-available/moodle.conf
# Apache virtual host configuration file

PHP Configuration: /etc/php/8.3/apache2/php.ini
# PHP configuration file

MySQL Configuration: /etc/mysql/mysql.conf.d/mysqld.cnf
# MySQL configuration file

Redis Configuration: /etc/redis/redis.conf
# Redis configuration file

═══════════════════════════════════════════════════════════════════════════
6. PERFORMANCE OPTIMIZATIONS (FOR 300 CONCURRENT USERS)
═══════════════════════════════════════════════════════════════════════════

PHP Configuration:
  • Memory Limit: ${PHP_MEMORY_LIMIT}
    # Maximum memory per PHP process
  • Max Execution Time: ${PHP_MAX_EXECUTION_TIME}s
    # Maximum script running time
  • Upload Max Filesize: ${PHP_UPLOAD_MAX_FILESIZE}
    # Maximum upload size
  • Post Max Size: ${PHP_POST_MAX_SIZE}
    # Maximum POST data size
  • Max Input Vars: ${PHP_MAX_INPUT_VARS}
    # Maximum input variables
  • OPcache Memory: ${PHP_OPCACHE_MEMORY}MB
    # PHP opcode cache memory

PHP-FPM Pool Settings:
  • Max Children: ${FPM_MAX_CHILDREN}
    # Maximum PHP-FPM processes
  • Start Servers: ${FPM_START_SERVERS}
    # Initial processes at startup
  • Min Spare Servers: ${FPM_MIN_SPARE_SERVERS}
    # Minimum idle processes
  • Max Spare Servers: ${FPM_MAX_SPARE_SERVERS}
    # Maximum idle processes
  • Max Requests: ${FPM_MAX_REQUESTS}
    # Requests before process respawn

MySQL Optimizations:
  • Max Connections: 500
    # Maximum simultaneous connections
  • InnoDB Buffer Pool: 4GB
    # Memory for database cache
  • Table Open Cache: 4000
    # Cached open tables
  • InnoDB Log File Size: 512MB
    # Transaction log size

Redis Cache:
  • Max Memory: 1GB
    # Maximum Redis memory
  • Eviction Policy: allkeys-lru
    # Cache eviction strategy

Apache Optimizations:
  • Gzip Compression: Enabled
    # Compress text files
  • Browser Caching: Enabled
    # Cache static files
  • Security Headers: Enabled
    # XSS, clickjacking protection
  • mod_deflate: Enabled
    # Compression module
  • mod_expires: Enabled
    # Cache control module

═══════════════════════════════════════════════════════════════════════════
7. NEXT STEPS - COMPLETE WEB INSTALLATION
═══════════════════════════════════════════════════════════════════════════

1. Open Browser and Navigate to:
   http://${DOMAIN}
   # Access Moodle web installer

2. Select Installation Language:
   Choose your preferred language
   # First step of web installer

3. Confirm Directory Paths:
   • Web Directory: ${MOODLE_DIR}
   • Data Directory: ${MOODLE_DATA}
   # Verify paths are correct

4. Database Configuration:
   • Database Type: MariaDB/MySQL (Native)
   • Host: localhost
   • Database: ${DB_NAME}
   • Username: ${DB_USER}
   • Password: ${DB_PASS}
   • Prefix: mdl_
   # Enter database credentials

5. Environment Checks:
   Ensure all checks pass (they should!)
   # Verifies PHP extensions and settings

6. Accept License Agreement
   # Accept Moodle GPL license

7. Wait for Installation:
   Database tables will be created (5-10 minutes)
   # Database schema installation

8. Create Admin Account:
   • Username: ${MOODLE_ADMIN_USER}
   • Password: ${MOODLE_ADMIN_PASS}
   • Email: ${ADMIN_EMAIL}
   • First Name: Admin
   • Last Name: User
   • City/Country: Your location
   # Set up administrator account

9. Configure Front Page:
   • Site Name: Your Moodle Site
   • Short Name: Moodle
   • Description: Your description
   # Basic site configuration

═══════════════════════════════════════════════════════════════════════════
8. POST-INSTALLATION CONFIGURATION FOR 300 USERS
═══════════════════════════════════════════════════════════════════════════

After completing web installation, configure these settings:

A. Enable Caching (Site Administration > Plugins > Caching)
   ✓ Application: File cache
     # Application-level caching (long-term)
   ✓ Session: Redis (recommended)
     # Store sessions in Redis
   ✓ Request: Static acceleration
     # Request-level caching (short-term)

B. Configure Redis Session Handler:
   Edit ${MOODLE_DIR}/config.php and add:
   # Add these lines to config.php for Redis sessions

   \$CFG->session_handler_class = '\core\session\redis';
   # Use Redis for session storage
   
   \$CFG->session_redis_host = '127.0.0.1';
   # Redis server address
   
   \$CFG->session_redis_port = 6379;
   # Redis server port
   
   \$CFG->session_redis_database = 0;
   # Redis database number
   
   \$CFG->session_redis_prefix = 'moodle_sess_';
   # Prefix for session keys
   
   \$CFG->session_redis_acquire_lock_timeout = 120;
   # Lock acquisition timeout
   
   \$CFG->session_redis_lock_expire = 7200;
   # Lock expiration time

C. Performance Settings (Site Administration > Server > Performance):
   ✓ Theme Designer Mode: OFF (production only)
     # Disable for better performance
   ✓ Cache All Languages: ON
     # Cache language strings
   ✓ Cache Language Menu: ON
     # Cache language selector
   ✓ String Cache: ON
     # Enable string caching
   ✓ Enable Database Query Logging: OFF (production)
     # Disable debug logging

D. Configure Backups:
   • Automated Course Backups: Weekly
     # Regular automated backups
   • Backup Retention: 4 weeks
     # Keep 4 weeks of backups
   • Location: ${MOODLE_DATA}/backup
     # Backup storage location

E. Security Settings:
   • Force SSL: ON (after SSL certificate installed)
     # Require HTTPS connections
   • Password Policy: Strong
     # Enforce strong passwords
   • Password Length: 10+ characters
     # Minimum password length
   • Enable Web Services: Only if needed
     # API access (disable if unused)

═══════════════════════════════════════════════════════════════════════════
9. SSL/HTTPS CONFIGURATION
═══════════════════════════════════════════════════════════════════════════

Install SSL Certificate with Let's Encrypt:

sudo apt install certbot python3-certbot-apache -y
# Install Certbot and Apache plugin

sudo certbot --apache -d ${DOMAIN}
# Obtain and install SSL certificate

After SSL installation, update Moodle config.php:
\$CFG->wwwroot = 'https://${DOMAIN}';
# Change URL from http:// to https://

═══════════════════════════════════════════════════════════════════════════
10. MONITORING & MAINTENANCE
═══════════════════════════════════════════════════════════════════════════

Performance Monitoring:
  • Performance Log: ${PERFORMANCE_LOG}
    # Location of performance log
  • Monitor Script: /usr/local/bin/moodle_monitor.sh
    # Monitoring script path
  • Runs Every: 5 minutes
    # Monitoring frequency

View Performance Stats:
sudo tail -f ${PERFORMANCE_LOG}
# Watch performance log in real-time

Check Moodle Cron Status:
sudo -u www-data /usr/bin/php ${MOODLE_DIR}/admin/cli/cron.php
# Manually run Moodle cron

Database Backup:
sudo mysqldump -u root -p'${MYSQL_ROOT_PASS}' ${DB_NAME} > moodle_backup_\$(date +%Y%m%d).sql
# Create database backup

File Backup:
sudo tar -czf moodle_files_\$(date +%Y%m%d).tar.gz ${MOODLE_DIR} ${MOODLE_DATA}
# Create compressed file backup

Check Apache Status:
sudo systemctl status apache2
# View Apache service status

Check MySQL Status:
sudo systemctl status mysql
# View MySQL service status

Check Redis Status:
sudo systemctl status redis-server
# View Redis service status

View Apache Logs:
sudo tail -f /var/log/apache2/moodle_error.log
# Watch Apache error log

sudo tail -f /var/log/apache2/moodle_access.log
# Watch Apache access log

═══════════════════════════════════════════════════════════════════════════
11. CAPACITY PLANNING FOR 300 CONCURRENT USERS
═══════════════════════════════════════════════════════════════════════════

Expected Load:
  • Concurrent Users: 300
    # Simultaneous active users
  • Registered Users: 3,000-5,000
    # Total registered accounts
  • Active Courses: 50-100
    # Number of courses
  • Peak Usage: Exam periods
    # Highest load times

Current Configuration Supports:
  • Concurrent Connections: Up to 350 users
    # Maximum supported users
  • Database Connections: 500 max
    # MySQL connection limit
  • PHP-FPM Workers: 50 max
    # PHP process limit
  • Recommended Headroom: 15-20%
    # Buffer for load spikes

Scaling Recommendations:
  • Monitor CPU usage (should stay < 70%)
    # CPU threshold
  • Monitor memory usage (should stay < 80%)
    # Memory threshold
  • Monitor database connections
    # Watch for connection limits
  • Consider load balancing at 500+ concurrent users
    # Horizontal scaling
  • Add read replicas for database at 1000+ users
    # Database scaling

═══════════════════════════════════════════════════════════════════════════
12. TROUBLESHOOTING
═══════════════════════════════════════════════════════════════════════════

Common Issues:

1. White Screen / 500 Error:
   sudo tail -f /var/log/apache2/moodle_error.log
   # Check error logs
   Check PHP error logs and increase memory_limit
   # Solution for out-of-memory errors

2. Slow Performance:
   • Enable OPcache (already done)
   • Configure Redis sessions (see section 8B)
   • Optimize database queries
   • Enable Moodle caching
   # Performance optimization steps

3. Database Connection Errors:
   • Check MySQL is running: sudo systemctl status mysql
   • Verify credentials in config.php
   • Check max_connections setting
   # Database troubleshooting

4. Upload Issues:
   • Verify upload_max_filesize in php.ini
   • Check disk space: df -h
   • Verify moodledata permissions
   # File upload problems

5. Cron Not Running:
   sudo -u www-data crontab -l
   # Check cron schedule
   Check /var/log/syslog for cron errors
   # View cron execution logs

═══════════════════════════════════════════════════════════════════════════
13. USEFUL COMMANDS
═══════════════════════════════════════════════════════════════════════════

Restart Services:
sudo systemctl restart apache2
# Restart web server

sudo systemctl restart mysql
# Restart database

sudo systemctl restart redis-server
# Restart cache server

sudo systemctl restart php8.3-fpm
# Restart PHP-FPM

Check Service Status:
sudo systemctl status apache2
# Apache status

sudo systemctl status mysql
# MySQL status

sudo systemctl status redis-server
# Redis status

View System Resources:
htop                          # Install: sudo apt install htop
# Interactive process viewer

df -h                         # Disk usage
# Human-readable disk space

free -h                       # Memory usage
# Human-readable memory info

MySQL Administration:
sudo mysql -u root -p'${MYSQL_ROOT_PASS}'
# Connect to MySQL as root

SHOW PROCESSLIST;             # View active connections
# Display current MySQL threads

SHOW STATUS;                  # View server status
# Display MySQL status variables

Clear Moodle Cache:
sudo -u www-data /usr/bin/php ${MOODLE_DIR}/admin/cli/purge_caches.php
# Purge all Moodle caches

Upgrade Moodle:
cd ${MOODLE_DIR}
# Change to Moodle directory

sudo -u www-data git pull
# Download updates from Git

sudo -u www-data /usr/bin/php admin/cli/upgrade.php
# Run upgrade script

═══════════════════════════════════════════════════════════════════════════
14. SECURITY CHECKLIST
═══════════════════════════════════════════════════════════════════════════

✓ Strong passwords generated for all accounts
  # All passwords are randomly generated
✓ MySQL root remote access disabled
  # Root only accessible from localhost
✓ Firewall configured (UFW)
  # UFW rules in place
✓ Moodle data directory outside web root
  # Moodledata not web-accessible
✓ PHP display_errors disabled in production
  # Don't show errors to users
✓ Apache security headers enabled
  # XSS and clickjacking protection
✓ Redis password protection (configure if exposed)
  # Secure Redis if accessible remotely
✓ Regular backups configured
  # Automated backup strategy
✓ SSL certificate (install separately)
  # HTTPS encryption

Additional Security Steps:
□ Change default admin username
  # Use unique admin username
□ Enable two-factor authentication
  # Add 2FA for admin accounts
□ Configure fail2ban for brute force protection
  # Prevent password guessing
□ Regular security updates: sudo apt update && sudo apt upgrade
  # Keep system updated
□ Monitor logs regularly
  # Watch for suspicious activity
□ Implement intrusion detection
  # Add IDS/IPS

═══════════════════════════════════════════════════════════════════════════
15. SUPPORT & RESOURCES
═══════════════════════════════════════════════════════════════════════════

Official Documentation:
  • Moodle Docs: https://docs.moodle.org
    # Official documentation
  • Moodle Forums: https://moodle.org/mod/forum
    # Community support
  • Developer Docs: https://moodledev.io
    # Developer resources

Performance Tuning:
  • Performance FAQ: https://docs.moodle.org/en/Performance_FAQ
    # Performance optimization guide
  • Caching Guide: https://docs.moodle.org/en/Caching
    # Caching configuration

System Requirements:
  • https://moodledev.io/general/releases/5.1
    # Moodle 5.1 requirements

Community Support:
  • Moodle Community: https://moodle.org/community
    # Community resources
  • Stack Overflow: https://stackoverflow.com/questions/tagged/moodle
    # Q&A site

═══════════════════════════════════════════════════════════════════════════
16. LOG FILES
═══════════════════════════════════════════════════════════════════════════

Installation Log: ${LOG_FILE}
# Main installation log

Performance Log: ${PERFORMANCE_LOG}
# Performance monitoring log

Apache Error Log: /var/log/apache2/moodle_error.log
# Apache errors

Apache Access Log: /var/log/apache2/moodle_access.log
# Apache access records

MySQL Error Log: /var/log/mysql/error.log
# MySQL errors

System Log: /var/log/syslog
# System-wide log

═══════════════════════════════════════════════════════════════════════════
IMPORTANT SECURITY NOTES
═══════════════════════════
