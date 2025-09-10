import React, { useState, useEffect, useCallback } from "react";
import axios from "axios";
import "./EnhancedSpellBee.css";
import AHLISLOGO from "../assets/AHLISLOGO.png";
import SHSLOGO from "../assets/SHSLOGO.png";
import errorSound from "../assets/Wrong.mp3";

const EnhancedSpellBee = () => {
  const [word, setWord] = useState(null);
  const [showLogos, setShowLogos] = useState(true);
  const [currentSheet, setCurrentSheet] = useState(null);
  const [remainingWords, setRemainingWords] = useState(0);
  const [isIncorrect, setIsIncorrect] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState(null);
  const [showInstructions, setShowInstructions] = useState(false);
  const [lastAction, setLastAction] = useState(null);
  const [systemStatus, setSystemStatus] = useState(null);
  const [retryCount, setRetryCount] = useState(0);
  const [maxRetries] = useState(3);

  // Initialize backup system
  useEffect(() => {
    if (window.spellBeeBackup) {
      const status = window.spellBeeBackup.getSystemStatus();
      setSystemStatus(status);
    }
  }, []);

  // Enhanced error handling with retry mechanism
  const handleApiError = useCallback(
    (error, action, retryFunction = null) => {
      console.error(`Error in ${action}:`, error);

      if (retryCount < maxRetries && retryFunction) {
        setRetryCount((prev) => prev + 1);
        setError(
          `Error: ${action} failed. Retrying... (${
            retryCount + 1
          }/${maxRetries})`
        );

        // Retry after 2 seconds
        setTimeout(() => {
          retryFunction();
        }, 2000);
      } else {
        setError(
          `Error: ${action} failed. Please check your connection and try again.`
        );
        setRetryCount(0);
      }

      setIsLoading(false);

      // Auto-clear error after 5 seconds
      setTimeout(() => {
        setError(null);
        setRetryCount(0);
      }, 5000);
    },
    [retryCount, maxRetries]
  );

  // Enhanced word fetching with loading states
  const fetchWord = useCallback(
    async (difficulty) => {
      setIsLoading(true);
      setError(null);

      const fetchWordData = async () => {
        try {
          const response = await axios.get(
            `http://127.0.0.1:8000/api/v1/random_word/${difficulty}`
          );
          setWord(response.data);
          setShowLogos(false);
          setCurrentSheet(difficulty);
          setIsIncorrect(false);

          // Fetch remaining words count
          const remainingResponse = await axios.get(
            `http://127.0.0.1:8000/api/v1/remaining_words/${difficulty}`
          );
          setRemainingWords(remainingResponse.data.remaining);

          setLastAction(null);
          setIsLoading(false);
          setRetryCount(0); // Reset retry count on success
        } catch (error) {
          handleApiError(error, "fetching word", fetchWordData);
        }
      };

      await fetchWordData();
    },
    [handleApiError]
  );

  // Enhanced reset with confirmation
  const resetWords = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    setLastAction("Resetting all words...");

    try {
      const response = await axios.post(
        "http://127.0.0.1:8000/api/v1/reset_words"
      );
      console.log(response.data.message);
      setWord(null);
      setShowLogos(true);
      setCurrentSheet(null);
      setRemainingWords(0);
      setIsIncorrect(false);
      setLastAction(null);
      setIsLoading(false);
    } catch (error) {
      handleApiError(error, "resetting words");
    }
  }, [handleApiError]);

  // Enhanced keypress handler with better feedback
  const handleKeyPress = useCallback(
    (event) => {
      // Prevent default to avoid page scrolling with spacebar
      if (event.key === " ") {
        event.preventDefault();
      }

      const difficulty = parseInt(event.key, 10);

      if (difficulty >= 1 && difficulty <= 5) {
        fetchWord(difficulty);
      } else if (event.key.toLowerCase() === "r") {
        resetWords();
      } else if (event.key.toLowerCase() === "b") {
        setWord(null);
        setShowLogos(true);
        setIsIncorrect(false);
        setLastAction(null);
      } else if (event.key === " ") {
        setIsIncorrect(true);
        setLastAction(null);

        // Enhanced audio feedback
        const errorAudio = new Audio(errorSound);
        errorAudio.playbackRate = 1.5;
        errorAudio.currentTime = 0;
        errorAudio.play().catch((e) => console.log("Audio play failed:", e));
      } else if (event.key.toLowerCase() === "h") {
        // Toggle instructions with 'H' key
        setShowInstructions(!showInstructions);
      }
    },
    [fetchWord, resetWords, showInstructions]
  );

  // Setup event listeners and initial state
  useEffect(() => {
    window.addEventListener("keypress", handleKeyPress);

    return () => {
      window.removeEventListener("keypress", handleKeyPress);
    };
  }, [handleKeyPress]);

  return (
    <div id="background-container">
      {/* Enhanced Header with better visibility */}
      {showLogos && (
        <div className="header">
          <img src={AHLISLOGO} alt="AHLIS Logo" className="logo" />
        </div>
      )}

      {/* Floating Help Button */}
      <div id="floating-help">
        Press <span className="help-key">H</span> for help
      </div>

      {/* Instructions Overlay */}
      {showInstructions && (
        <div className="instructions-overlay">
          <div className="instructions-content">
            <h2>Keyboard Controls</h2>
            <div className="instruction-grid">
              <div className="instruction-item">
                <span className="key">1-5</span>
                <span className="description">
                  Get word from difficulty level
                </span>
              </div>
              <div className="instruction-item">
                <span className="key">R</span>
                <span className="description">Reset all words</span>
              </div>
              <div className="instruction-item">
                <span className="key">B</span>
                <span className="description">Go back to main screen</span>
              </div>
              <div className="instruction-item">
                <span className="key">SPACE</span>
                <span className="description">Mark word as incorrect</span>
              </div>
              <div className="instruction-item">
                <span className="key">H</span>
                <span className="description">
                  Show/hide these instructions
                </span>
              </div>
            </div>
            <p className="instructions-note">
              Press H to hide these instructions
            </p>
          </div>
        </div>
      )}

      {/* Main Content */}
      <div id="content-container">
        {word ? (
          <>
            {/* Loading indicator */}
            {isLoading && (
              <div className="loading-overlay">
                <div className="loading-spinner"></div>
                <p>Loading word...</p>
              </div>
            )}

            {/* Word Display */}
            <div
              id="word-container"
              className={`${isIncorrect ? "incorrect" : ""} ${
                isLoading ? "loading" : ""
              }`}
            >
              {word.word}
            </div>

            {/* Word Details */}
            <div
              id="details-container"
              className={`${isIncorrect ? "incorrect" : ""} ${
                isLoading ? "loading" : ""
              }`}
            >
              <div className="detail-item">
                <span className="detail-label part-of-speech">
                  Part of Speech:
                </span>
                <span className="detail-value">{word.part_of_speech}</span>
              </div>
              <div className="detail-item">
                <span className="detail-label origin">Origin:</span>
                <span className="detail-value">{word.origin}</span>
              </div>
              <div className="detail-item">
                <span className="detail-label">Meaning:</span>
                <span className="detail-value">{word.meaning}</span>
              </div>
              <div className="detail-item">
                <span className="detail-label">Sentence:</span>
                <span className="detail-value">{word.sentence}</span>
              </div>
            </div>
          </>
        ) : (
          <div id="initial-container">
            <div id="initial-word-container">AHLIS SPELLBEE 2025</div>
            <div id="additional-text-2">
              Created by Latent Space & Sanjok Mangrati
            </div>
          </div>
        )}
      </div>

      {/* Enhanced Status Bar */}
      <div id="status-container">
        {/* Level and Word Count Info */}
        {word && (
          <div className="status-info">
            <span className="status-label">Level:</span>
            <span className="status-value">{currentSheet}</span>
            <span className="status-separator">|</span>
            <span className="status-label">Words Remaining:</span>
            <span className="status-value">{remainingWords}</span>
          </div>
        )}

        {/* Last Action Display */}
        {lastAction && (
          <div className="last-action">
            <span className="action-text">{lastAction}</span>
          </div>
        )}

        {/* Error Display */}
        {error && (
          <div className="error-message">
            <span className="error-text">{error}</span>
          </div>
        )}

        {/* System Status */}
        {systemStatus && (
          <div className="system-status">
            <span className="status-indicator">
              System: <span className="status-healthy">Healthy</span>
            </span>
            <span className="backup-count">
              Backups: {systemStatus.backups}
            </span>
          </div>
        )}
      </div>
    </div>
  );
};

export default EnhancedSpellBee;
