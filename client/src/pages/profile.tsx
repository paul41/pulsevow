import { type FormEvent, useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../context/authContext";
import "../styles/pulsevow.css";

const interests = [
  "Banking",
  "Technology",
  "Markets",
  "Economy",
  "Startups",
  "Real Estate",
  "Energy",
  "Policy",
];

const locations = ["Agartala", "Agra", "Ahmedabad", "Aizawl", "Ajmer", "Akola", "Aligarh", "Amravati", "Amritsar", "Aurangabad", "Bengaluru", "Bhopal", "Bhubaneswar", "Chandigarh", "Chennai", "Coimbatore", "Cuttack", "Dehradun", "Delhi", "Dhanbad", "Dibrugarh", "Dispur", "Faridabad", "Gangtok", "Ghaziabad", "Gorakhpur", "Guntur", "Gurugram", "Guwahati", "Gwalior", "Haridwar", "Hyderabad", "Imphal", "Indore", "Itanagar", "Jabalpur", "Jaipur", "Jalandhar", "Jammu", "Jamshedpur", "Jhansi", "Jodhpur", "Kanpur", "Kochi", "Kohima", "Kolkata", "Kozhikode", "Lucknow", "Ludhiana", "Madurai", "Mangaluru", "Meerut", "Mumbai", "Mysuru", "Nagpur", "Nashik", "Navi Mumbai", "Noida", "Panaji", "Patna", "Prayagraj", "Puducherry", "Pune", "Raipur", "Rajkot", "Ranchi", "Rourkela", "Salem", "Shillong", "Shimla", "Siliguri", "Srinagar", "Surat", "Thane", "Thiruvananthapuram", "Tiruchirappalli", "Udaipur", "Ujjain", "Vadodara", "Varanasi", "Vijayawada", "Visakhapatnam", "Warangal"]

const languages = [
  { code: "en", label: "English" },
  { code: "hi", label: "हिन्दी" },
  { code: "bn", label: "বাংলা" },
  { code: "ta", label: "தமிழ்" },
  { code: "te", label: "తెలుగు" },
  { code: "mr", label: "मराठी" },
  { code: "kn", label: "ಕನ್ನಡ" },
];

const industrySector = ["Banking & Financial Services", "Information Technology (IT)", "Stock Market & Capital Markets", "Real Estate & Infrastructure", "Energy & Power", "Automobile & EV", "Telecommunications", "Healthcare & Pharmaceuticals", "Manufacturing & Industrial", "E-commerce & Retail", "FMCG & Consumer Goods", "Oil & Gas", "Metals & Mining", "Agriculture & Food Processing", "Startups & Venture Capital", "Defence & Aerospace", "Logistics & Transportation", "Renewable Energy", "Media & Entertainment", "Tourism & Hospitality", "Industry Trends", "Government Policies & Regulations", "Mergers & Acquisitions", "Quarterly Earnings", "Major Investments", "Market Competition", "Supply Chain Updates"];


export default function Profile() {
  const navigate = useNavigate();

  const {
    user,
    loading: authLoading,
    logoutUser,
  } = useAuth();

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [language, setLanguage] = useState("en");
  const [selected, setSelected] = useState([
    "Technology",
    "Markets",
    "Economy",
  ]);
  const [newsletter, setNewsletter] = useState(true);
  const [saved, setSaved] = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);
  const [location, setLocation] = useState("Andhra Pradesh");
  const [industry, setIndustry] = useState<string[]>([])

  //const [personalizedStories, setPersonalizedStories] = useState(true);

  /*
   * Populate profile fields from AuthProvider.
   */
  useEffect(() => {
    if (!user) {
      return;
    }

    setName(user.name ?? "");
    setEmail(user.email ?? "");
  }, [user]);

  /*
   * Generate initials from the authenticated user's name.
   *
   * Sourav Paul -> SP
   * Sourav -> SO
   */
  const getUserInitials = () => {
    if (!user?.name?.trim()) {
      return "PV";
    }

    const parts = user.name.trim().split(/\s+/);

    if (parts.length === 1) {
      return parts[0].slice(0, 2).toUpperCase();
    }

    return parts
      .slice(0, 2)
      .map((part) => part[0])
      .join("")
      .toUpperCase();
  };

  const toggleInterest = (interest: string) => {
    setSelected((items) =>
      items.includes(interest)
        ? items.filter((item) => item !== interest)
        : [...items, interest],
    );
  };

  const toggleIndustries = (industrySector: string) => {
    setIndustry((industryList) =>
      industryList.includes(industrySector)
        ? industryList.filter((list) => list !== industrySector)
        : [...industryList, industrySector],
    );
  };



  const save = (event: FormEvent) => {
    event.preventDefault();
    console.log("Preferences data:", {
      name,
      email,
      language,
      interests: selected,
      newsletter,
      location,
      industry
      //personalizedStories
    });
    setSaved(true);

    window.setTimeout(() => {
      setSaved(false);
    }, 2200);
  };

  const handleLogout = async () => {
    if (loggingOut) {
      return;
    }

    try {
      setLoggingOut(true);

      await logoutUser();

      navigate("/login", { replace: true });
    } finally {
      setLoggingOut(false);
    }
  };

  if (authLoading) {
    return (
      <div className="pulsevow-app profile-page">
        <main className="profile-main">
          <div className="profile-intro">
            <h1>Loading your profile...</h1>
          </div>
        </main>
      </div>
    );
  }

  /*
   * If the user is not authenticated, don't render
   * the private profile page.
   */
  if (!user) {
    return null;
  }

  return (
    <div className="pulsevow-app profile-page">
      <header className="topnav">
        <Link className="brand" to="/">
          <div className="mark">P</div>

          <div>
            <span className="name">PulseVow</span>
            <span className="tag">Beyond News. Intel Insight.</span>
          </div>
        </Link>

        <div className="nav-right">
          <Link
            className="profile-nav-home"
            to="/"
          >
            Back to PulseVow
          </Link>

          <div
            className="avatar"
            title={user.name}
            aria-label={`Profile for ${user.name}`}
          >
            {getUserInitials()}
          </div>
        </div>
      </header>

      <main className="profile-main">
        <div className="profile-intro">
          <h1>Your profile</h1>

          <p>
            Shape what PulseVow brings to you. Your
            interests influence personalized stories,
            sector intelligence and monthly briefs.
          </p>
        </div>

        <form
          className="profile-grid"
          onSubmit={save}
        >
          <section className="profile-card profile-card-wide">
            <div className="profile-card-head">
              <div>
                <h2>Personal information</h2>
                <p>Basic account details.</p>
              </div>

              <div className="profile-avatar-large">
                {getUserInitials()}
              </div>
            </div>

            <div className="profile-fields">
              <label>
                Full name
                <input
                  value={name}
                  onChange={(e) =>
                    setName(e.target.value)
                  }
                />
              </label>

              <label>
                Email address
                <input
                  type="email"
                  value={email}
                  onChange={(e) =>
                    setEmail(e.target.value)
                  }
                  readOnly
                />
              </label>

              <label>
                Preferred language
                <select
                  value={language}
                  onChange={(e) =>
                    setLanguage(e.target.value)
                  }
                >
                  {languages.map((item) => (
                    <option key={item.code} value={item.code}>
                      {item.label}
                    </option>
                  ))}
                </select>
              </label>

              <label>
                Location
                <select
                  value={location}
                  onChange={(e) =>
                    setLocation(e.target.value)
                  }
                >
                  {locations.map((locationName) => (
                    <option key={locationName} value={locationName}>
                      {locationName}
                    </option>
                  ))}
                </select>
              </label>

            </div>
          </section>

          <section className="profile-card profile-card-wide">
            <div className="profile-card-head">
              <div>
                <h2>News interests</h2>
                <p>
                  Select the areas you want PulseVow
                  to prioritize.
                </p>
              </div>
            </div>

            <div className="interest-grid">
              {interests.map((interest) => {
                const isSelected =
                  selected.includes(interest);

                return (
                  <button
                    key={interest}
                    type="button"
                    className={`interest-chip ${isSelected ? "selected" : ""
                      }`}
                    onClick={() =>
                      toggleInterest(interest)
                    }
                  >
                    {isSelected ? "✓" : "+"}{" "}
                    {interest}
                  </button>
                );
              })}
            </div>
          </section>

          <section className="profile-card profile-card-wide">
            <div className="profile-card-head">
              <div>
                <h2>Industry & Sector Watch</h2>
                <p>
                  Select the Industries and Sectors you want PulseVow
                  to prioritize.
                </p>
              </div>
            </div>

            <div className="interest-grid">
              {industrySector.map((industries) => {
                const isIndustrySelected =
                  industry.includes(industries);

                return (
                  <button
                    key={industries}
                    type="button"
                    className={`interest-chip ${isIndustrySelected ? "industry" : ""
                      }`}
                    onClick={() =>
                      toggleIndustries(industries)
                    }
                  >
                    {isIndustrySelected ? "✓" : "+"}{" "}
                    {industries}
                  </button>
                );
              })}
            </div>
          </section>


          <section className="profile-card">
            <h2>Personalized intelligence</h2>

            <p className="profile-description">
              Use your interests to tailor
              recommendations and sector-level
              intelligence.
            </p>

            {/* <div className="setting-row">
              <div>
                <strong>
                  Personalized stories
                </strong>

                <span>
                  Show stories connected to your
                  interests.
                </span>
              </div>

              <button
                type="button"
                className={`setting-toggle ${personalizedStories ? 'on' : ''}`}
                onClick={() => setPersonalizedStories(!personalizedStories)}
                aria-label="Toggle personalized stories"
              >
                <span />
              </button>
            </div> */}

            <div className="setting-row">
              <div>
                <strong>Daily newsletter</strong>

                <span>
                  Receive a concise intelligence
                  briefing.
                </span>
              </div>

              <button
                type="button"
                className={`toggle ${newsletter ? "on" : ""
                  }`}
                onClick={() =>
                  setNewsletter(!newsletter)
                }
                aria-label={
                  newsletter
                    ? "Disable daily newsletter"
                    : "Enable daily newsletter"
                }
              >
                <span />
              </button>
            </div>
          </section>

          <section className="profile-card">
            <h2>Account</h2>

            <p className="profile-description">
              Manage your session and account access.
            </p>

            <button
              type="button"
              className="profile-action danger"
              onClick={handleLogout}
              disabled={loggingOut}
            >
              {loggingOut
                ? "Logging out..."
                : "Log out"}
            </button>

            <button
              type="button"
              className="profile-action"
            >
              Change password
            </button>
          </section>

          <div className="profile-save">
            <span>
              {saved
                ? "✓ Profile preferences saved"
                : "Your preferences are private to your PulseVow account."}
            </span>

            <button
              type="submit"
              className="auth-submit profile-submit"
            >
              Save preferences
            </button>
          </div>
        </form>
      </main>
    </div>
  );
}