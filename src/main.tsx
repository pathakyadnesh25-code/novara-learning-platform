import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import App from "./App";
import "./styles.css";

class AppErrorBoundary extends React.Component<{children:React.ReactNode},{hasError:boolean}> {
  state = { hasError: false };
  static getDerivedStateFromError() { return { hasError: true }; }
  componentDidCatch(error: Error) { console.error("NOVARA render error:", error); }
  render() {
    if (this.state.hasError) {
      return <main style={{minHeight:"100vh",display:"grid",placeItems:"center",padding:24,background:"#f4f5f1",color:"#151b2b",fontFamily:"system-ui"}}>
        <section style={{maxWidth:560,textAlign:"center"}}>
          <div style={{fontSize:12,letterSpacing:4,fontWeight:800,color:"#3548d4"}}>NOVARA / RECOVERY</div>
          <h1 style={{fontSize:"clamp(36px,7vw,64px)",lineHeight:1,letterSpacing:"-.06em"}}>We hit a temporary interruption.</h1>
          <p style={{lineHeight:1.8,color:"#657080"}}>The page could not render correctly. Your reading data has not been intentionally changed. Reload the website to try again.</p>
          <button onClick={()=>window.location.reload()} style={{padding:"14px 22px",background:"#151b2b",color:"white",border:0,cursor:"pointer",fontWeight:700}}>Reload NOVARA</button>
          <p style={{fontSize:12,color:"#7b8492",marginTop:22}}>If this continues, share the browser console error with the NOVARA developer.</p>
        </section>
      </main>;
    }
    return this.props.children;
  }
}

const rootElement = document.getElementById("root");
if (!rootElement) throw new Error("NOVARA root element was not found in index.html");

ReactDOM.createRoot(rootElement).render(
  <React.StrictMode>
    <AppErrorBoundary>
      <BrowserRouter>
        <App />
      </BrowserRouter>
    </AppErrorBoundary>
  </React.StrictMode>
);
