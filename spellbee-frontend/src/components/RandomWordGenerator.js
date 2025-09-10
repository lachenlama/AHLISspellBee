import React, { useState, useEffect } from "react";
import axios from "axios";
import "./App.css";
import AHLISLOGO from "../assets/AHLISLOGO.png";
import SHSLOGO from "../assets/SHSLOGO.png";
import errorSound from "../assets/Wrong.mp3";

const RandomWordGenerator = () => {
  const [word, setWord] = useState(null);
  const [showLogos, setShowLogos] = useState(true); // State to control logo visibility
  const [currentSheet, setCurrentSheet] = useState(null); // State to track the current sheet number
  const [remainingWords, setRemainingWords] = useState(0); // State to track remaining unused words
  const [isIncorrect, setIsIncorrect] = useState(false); // State to indicate incorrect spelling
  const errorAudio = new Audio(errorSound);

  // Function to fetch a word from the backend API
  const fetchWord = async (difficulty) => {
    try {
      const response = await axios.get(
        `http://127.0.0.1:8000/api/v1/random_word/${difficulty}`
      );
      setWord(response.data);
      setShowLogos(false); // Hide logos when a word is fetched
      setCurrentSheet(difficulty); // Set the current sheet number
      const remainingResponse = await axios.get(
        `http://127.0.0.1:8000/api/v1/remaining_words/${difficulty}`
      );
      setRemainingWords(remainingResponse.data.remaining); // Set the number of remaining unused words
      setIsIncorrect(false); // Reset the incorrect state
    } catch (error) {
      console.error("Error fetching word:", error);
    }
  };

  // Function to reset all words in the backend
  const resetWords = async () => {
    try {
      const response = await axios.post(
        "http://127.0.0.1:8000/api/v1/reset_words"
      );
      console.log(response.data.message);
      setWord(null); // Clear the current word display
      setShowLogos(true); // Show logos when reset
      setCurrentSheet(null); // Reset sheet number
      setRemainingWords(0); // Reset remaining words
      setIsIncorrect(false); // Reset the incorrect state
    } catch (error) {
      console.error("Error resetting words:", error);
    }
  };

  // Function to handle keypress events
  const handleKeyPress = (event) => {
    const difficulty = parseInt(event.key, 10);
    if (difficulty >= 1 && difficulty <= 5) {
      fetchWord(difficulty);
    } else if (event.key.toLowerCase() === "r") {
      resetWords();
    } else if (event.key.toLowerCase() === "b") {
      setWord(null); // Clear the word
      setShowLogos(true); // Show logos when 'b' is pressed
      setIsIncorrect(false); // Reset the incorrect state
    } else if (event.key === " ") {
      setIsIncorrect(true); // Mark the word as incorrect
      errorAudio.playbackRate = 1.5; // Set playback speed to 1.5x
      errorAudio.currentTime = 0; // Reset to the start of the audio
      errorAudio.play(); // Play the error sound
    }
  };

  // Function to generate random stars
  const generateStars = () => {
    const starContainer = document.getElementById("background-container");
    const starColors = {
      left: "#A9A9A9", // Soft Silver
      right: "#98FF98", // Light Blue
    };

    for (let i = 0; i < 70; i++) {
      const star = document.createElement("div");
      const isLeftSide = Math.random() < 0.5;
      star.className = "star";
      star.style.top = `${Math.random() * 100}vh`;
      star.style.left = `${
        isLeftSide ? Math.random() * 50 : 50 + Math.random() * 50
      }vw`;
      star.style.width = `${Math.random() * 6 + 2}px`; // Random size between 2px and 8px
      star.style.height = star.style.width;
      star.style.background = isLeftSide ? starColors.left : starColors.right;
      star.style.animationDuration = `${Math.random() * 2 + 1}s`; // Random animation duration
      starContainer.appendChild(star);
    }
  };

  // Attach the keypress event listener and generate stars when the component mounts
  useEffect(() => {
    window.addEventListener("keypress", handleKeyPress);
    generateStars();

    // Cleanup the event listener when the component unmounts
    return () => {
      window.removeEventListener("keypress", handleKeyPress);
    };
  }, [handleKeyPress]);

  return (
    <div id="background-container">
      {showLogos && ( // Only show logos when `showLogos` is true
        <div className="header">
          <img src={AHLISLOGO} alt="Logo 1" />
          <img src={SHSLOGO} alt="Logo 2" />
        </div>
      )}

      <div id="content-container">
        {word ? (
          <>
            <div id="word-container" className={isIncorrect ? "incorrect" : ""}>
              {word.word}
            </div>
            <div
              id="details-container"
              className={isIncorrect ? "incorrect" : ""}
            >
              <p>
                <strong>Part of Speech:</strong> {word.part_of_speech}
              </p>
              <p>
                <strong>Meaning:</strong> {word.meaning}
              </p>
              <p>
                <strong>Sentence:</strong> {word.sentence}
              </p>
              <p>
                <strong>Origin:</strong> {word.origin}
              </p>
            </div>
          </>
        ) : (
          <div id="initial-container">
            <div id="initial-word-container">AHLIS SPELLBEE, 2024</div>
            <div id="additional-text">
              VENUE - SACRED HEART SCHOOL, SILIGURI
            </div>
            <div id="additional-text-2">
              Created by Swaroop Lama & Tushar Pradhan
            </div>
          </div>
        )}
      </div>
      {currentSheet && (
        <div id="status-container">
          <p>
            {currentSheet}|{remainingWords}
          </p>
        </div>
      )}
    </div>
  );
};

export default RandomWordGenerator;
