"""
IC3 2024 State Report Scraper
===============================
Scrapes crime type victim counts and losses for all 50 states
from https://www.ic3.gov/annualreport/Reports/2024State/

Requirements:
    pip install selenium pandas openpyxl
    
    You also need ChromeDriver matching your Chrome version:
    https://googlechromelabs.github.io/chrome-for-testing/
    OR just install:
    pip install webdriver-manager

Usage:
    python ic3_scraper.py

Output:
    ic3_2024_all_states.xlsx  (two sheets: VictimCount, VictimLoss)
"""

import time
import pandas as pd
import selenium
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import Select, WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options

try:
    from webdriver_manager.chrome import ChromeDriverManager
    USE_WDM = True
except ImportError:
    USE_WDM = False

# ── All 50 states + DC as they appear in the IC3 dropdown ──────────────────
STATES = [
    "Alabama", "Alaska", "Arizona", "Arkansas", "California",
    "Colorado", "Connecticut", "Delaware", "District of Columbia",
    "Florida", "Georgia", "Hawaii", "Idaho", "Illinois", "Indiana",
    "Iowa", "Kansas", "Kentucky", "Louisiana", "Maine", "Maryland",
    "Massachusetts", "Michigan", "Minnesota", "Mississippi", "Missouri",
    "Montana", "Nebraska", "Nevada", "New Hampshire", "New Jersey",
    "New Mexico", "New York", "North Carolina", "North Dakota", "Ohio",
    "Oklahoma", "Oregon", "Pennsylvania", "Rhode Island", "South Carolina",
    "South Dakota", "Tennessee", "Texas", "Utah", "Vermont", "Virginia",
    "Washington", "West Virginia", "Wisconsin", "Wyoming"
]

URL = "https://www.ic3.gov/annualreport/Reports/2024State/"


def scrape_all_states():
    print("Starting IC3 scraper...")
    driver = make_driver()
    wait   = WebDriverWait(driver, 20)

    all_counts = {}
    all_losses = {}

    try:
        driver.get(URL)
        time.sleep(3)  # initial page load

        for state in STATES:
            print(f"  Scraping: {state} ...", end=" ", flush=True)
            try:
                # Bug 2 fixed: wait for the <select> dropdown, not the loss table
                dropdown_el = wait.until(
                    EC.presence_of_element_located((By.TAG_NAME, "select"))
                )
                sel = Select(dropdown_el)
                sel.select_by_visible_text(state)

                # Wait for BOTH tables to fully load after state change
                wait.until(EC.presence_of_element_located(
                    (By.XPATH, "//table[contains(., 'Crime Type by Victim Loss')]")
                ))
                time.sleep(0.5)  # Bug 1 fixed: sleep is outside wait.until()

                counts, losses = parse_tables(driver)
                all_counts[state] = counts
                all_losses[state] = losses
                print(f"✓ ({len(counts)} crime types)")

            except Exception as e:
                print(f"✗ ERROR: {e}")
                all_counts[state] = {}
                all_losses[state] = {}

    finally:
        driver.quit()

    return all_counts, all_losses
