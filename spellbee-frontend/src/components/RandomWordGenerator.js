import React, { useState, useEffect } from 'react';
import axios from 'axios';
import './App.css';
import AHLISLOGO from "../assets/AHLISLOGO.png"
import SHSLOGO from "../assets/SHSLOGO.png"

const RandomWordGenerator = () => {
  const [word, setWord] = useState(null);

  // Function to fetch a word from the backend API
  const fetchWord = async (difficulty) => {
    try {
      const response = await axios.get(`http://127.0.0.1:8000/api/v1/random_word/${difficulty}`);
      setWord(response.data);
    } catch (error) {
      console.error('Error fetching word:', error);
    }
  };

  // Function to reset all words in the backend
  const resetWords = async () => {
    try {
      const response = await axios.post('http://127.0.0.1:8000/api/v1/reset_words');
      console.log(response.data.message);
      setWord(null); // Clear the current word display
    } catch (error) {
      console.error('Error resetting words:', error);
    }
  };

  // Function to handle keypress events
  const handleKeyPress = (event) => {
    const difficulty = parseInt(event.key, 10);
    if (difficulty >= 1 && difficulty <= 5) {
      fetchWord(difficulty);
    } else if (event.key.toLowerCase() === 'r') {
      resetWords();
    }
  };

  // Function to generate random stars
  const generateStars = () => {
    const starContainer = document.getElementById('background-container');
    for (let i = 0; i < 100; i++) {
      const star = document.createElement('div');
      star.className = 'star';
      star.style.top = `${Math.random() * 100}vh`;
      star.style.left = `${Math.random() * 100}vw`;
      star.style.width = `${Math.random() * 6 + 4}px`; // Random size between 4px and 10px
      star.style.height = star.style.width;
      star.style.animationDuration = `${Math.random() * 2 + 1}s`; // Random animation duration
      starContainer.appendChild(star);
    }
  };

  // Attach the keypress event listener and generate stars when the component mounts
  useEffect(() => {
    window.addEventListener('keypress', handleKeyPress);
    generateStars();

    // Cleanup the event listener when the component unmounts
    return () => {
      window.removeEventListener('keypress', handleKeyPress);
    };
  }, []);

  return (
    <div id="background-container">
      <div className="header">
        <img src={AHLISLOGO} alt="Logo 1" />
        <img src={SHSLOGO} alt="Logo 2" />
      </div>

      <div id="content-container">
        {word ? (
          <>
            <div id="word-container">
              {word.word}
            </div>
            <div id="details-container">
              <p><strong>Part of Speech:</strong> {word.part_of_speech}</p>
              <p><strong>Meaning:</strong> {word.meaning}</p>
              <p><strong>Sentence:</strong> {word.sentence}</p>
              <p><strong>Origin:</strong> {word.origin}</p>
            </div>
          </>
        ) : (
          <div id="word-container">AHLIS SpellBee</div>
        )}
      </div>
    </div>
  );
};

export default RandomWordGenerator;
