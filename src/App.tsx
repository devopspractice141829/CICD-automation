import React from 'react';
import './App.css';

function App() {
  return (
    <div className="App">
      <header className="App-header">
        <h1>🚀 CI/CD React Application</h1>
        <p>Welcome to your fully automated CI/CD pipeline!</p>
        <div className="features">
          <div className="feature">
            <h3>✅ Automated Testing</h3>
            <p>ESLint, Prettier, TypeScript, and Jest</p>
          </div>
          <div className="feature">
            <h3>🐳 Docker Ready</h3>
            <p>Multi-stage builds with nginx</p>
          </div>
          <div className="feature">
            <h3>🚀 GitHub Actions</h3>
            <p>Complete CI/CD pipeline</p>
          </div>
        </div>
        <div className="status">
          <p>Build Status: <span className="success">✅ Success</span></p>
          <p>Deployment: <span className="success">✅ Automated</span></p>
        </div>
      </header>
    </div>
  );
}

export default App;
