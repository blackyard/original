import os;
import from dotenv {load_dotenv}
import from utils {get_current_datetime, get_current_date, get_current_month}
import from ai_integration{analyzing, response_generator, validate_credibility_score, format_bias_category}

glob env_loaded = load_dotenv();


# Enums
enum Topic {
    ENTERTAINMENT = "Entertainment",  
    BUSINESS = "Business",
    HEALTH = "Health",
    LIFESTYLE = "Lifestyle",
    SPORTS= "Sports",
    TECHNOLOGY = "Technology",
    POLITICS = "Politics",
    SCIENCE = "Science",
    WORLD = "World",
}

enum BiasCategory {
    FACTUAL = "Factual",
    BALANCED= "Balanced",
    SUBJECTIVE= "Subjective Influence",
    UNBALANCED = "Unbalanced",
    UNFAIR = "Unfair",
    MISLEADING = "Misleading",
    FALSE= "False",
    UNKNOWN = "Unknown"
}

enum Language {
    EN = "English",
    FR = "French",
    DE = "German",
    RU = "Russian",
    NL = "Dutch"

}

# Backend - Topic Node
node Topic {
    has text: str;
    has done: bool = False;
}

# Backend - Walkers
walker create_topic {
    has text: str;

    can create with `root entry {
        new_topic = here ++> Topic(text=self.text);
        report new_topic ;
    }
}

walker read_topics {
    can read with `root entry {
        visit [-->(`?Topic)];
    }

    can report_topics with Topic entry {
        report here ;
    }
}

walker toggle_topic {
    can toggle with Topic entry {
        here.done = not here.done;
        report here ;
    }
}

cl import from react { useState, useEffect}
cl import from '@jac-client/utils' { Router, Routes, Route, Link, Navigate, useNavigate, useLocation, jacSignup, jacLogin, jacLogout, jacIsLoggedIn }
cl import ".global.css";

# Frontend Components
cl {
    # Header Component
    def Header() -> any {
        isLoggedIn = jacIsLoggedIn();
        navigate = useNavigate();

        def handleLogout(e: any) -> None {
            e.preventDefault();
            jacLogout();
            navigate("/");
        }

        return <nav
            style={{
                "background": "#1e3a8a",
                "boxShadow": "0 2px 4px rgba(0, 0, 0, 0.1)"
            }}
        >
            <div
                style={{
                    "maxWidth": "1280px",
                    "margin": "0 auto",
                    "padding": "0 16px"
                }}
            >
                <div
                    style={{
                        "display": "flex",
                        "justifyContent": "space-between",
                        "alignItems": "center",
                        "height": "64px"
                    }}
                >
                    <div
                        style={{
                            "display": "flex",
                            "alignItems": "center"
                        }}
                    >
                        <Link
                            to="/"
                            style={{
                                "display": "flex",
                                "flexDirection": "column",
                                "textDecoration": "none"
                            }}
                        >
                            <span
                                style={{
                                    "fontSize": "24px",
                                    "fontWeight": "700",
                                    "color": "#ffffff",
                                    "lineHeight": "1.2"
                                }}
                            >
                                News Curator
                            </span>
                            <span
                                style={{
                                    "fontSize": "10px",
                                    "fontWeight": "600",
                                    "color": "#93c5fd",
                                    "letterSpacing": "0.1em",
                                    "textTransform": "uppercase"
                                }}
                            >
                                AI Powered Analysis
                            </span>
                        </Link>
                    </div>
                    <div
                        style={{
                            "display": "flex",
                            "alignItems": "center",
                            "gap": "24px"
                        }}
                    >
                    <Link
                            to="/"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            Home
                        </Link>
                        <Link
                            to="/sources"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            Sources
                        </Link>
                        <Link
                            to="/articles"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            Articles
                        </Link>
                        <Link
                            to="/topics"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            Topics
                        </Link>
                        <Link
                            to="/bias-chart"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            Bias Chart
                        </Link>
                        <Link
                            to="/ai-analyzer"
                            style={{
                                "color": "#ffffff",
                                "fontWeight": "500",
                                "textDecoration": "none",
                                "transition": "color 0.2s"
                            }}
                        >
                            AI Analyzer
                        </Link>
                        {(
                            <button
                                onClick={handleLogout}
                                style={{
                                    "background": "#ffffff",
                                    "color": "#1e3a8a",
                                    "fontWeight": "600",
                                    "padding": "8px 16px",
                                    "borderRadius": "6px",
                                    "border": "none",
                                    "cursor": "pointer",
                                    "transition": "background 0.2s"
                                }}
                            >
                                Logout
                            </button>
                        ) if isLoggedIn else (
                            <div
                                style={{
                                    "display": "flex",
                                    "alignItems": "center",
                                    "gap": "12px"
                                }}
                            >
                                <Link
                                    to="/login"
                                    style={{
                                        "color": "#ffffff",
                                        "fontWeight": "500",
                                        "textDecoration": "none",
                                        "transition": "color 0.2s"
                                    }}
                                >
                                    Login
                                </Link>
                                <Link
                                    to="/signup"
                                    style={{
                                        "background": "#3b82f6",
                                        "color": "#ffffff",
                                        "fontWeight": "600",
                                        "padding": "8px 16px",
                                        "borderRadius": "6px",
                                        "textDecoration": "none",
                                        "transition": "background 0.2s"
                                    }}
                                >
                                    Sign Up
                                </Link>
                            </div>
                        )}
                    </div>
                </div>
            </div>
        </nav>;
    }

    # Login Page
    def LoginPage() -> any {
        [email, setEmail] = useState("");
        [password, setPassword] = useState("");
        [error, setError] = useState("");
        navigate = useNavigate();

        async def handleLogin(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Please fill in all fields");
                return;
            }
            success = await jacLogin(email, password);
            if success {
                navigate("/");
            } else {
                setError("Invalid credentials");
            }
        }

        def handleEmailChange(e: any) -> None {
            setEmail(e.target.value);
        }

        def handlePasswordChange(e: any) -> None {
            setPassword(e.target.value);
        }

        errorDisplay = None;
        if error {
            errorDisplay = <div
                style={{
                    "color": "#dc2626",
                    "fontSize": "14px",
                    "marginBottom": "12px"
                }}
            >
                {error}
            </div>;
        }

        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6",
                    "display": "flex",
                    "alignItems": "center",
                    "justifyContent": "center",
                    "padding": "16px"
                }}
            >
                <div
                    style={{
                        "background": "#ffffff",
                        "borderRadius": "12px",
                        "boxShadow": "0 4px 6px rgba(0, 0, 0, 0.1)",
                        "padding": "32px",
                        "width": "100%",
                        "maxWidth": "400px"
                    }}
                >
                    <h2
                        style={{
                            "fontSize": "28px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "24px"
                        }}
                    >
                        Login
                    </h2>
                    <form onSubmit={handleLogin}>
                        <input
                            type="email"
                            value={email}
                            onChange={handleEmailChange}
                            placeholder="Email"
                            style={{
                                "width": "100%",
                                "padding": "12px",
                                "border": "1px solid #d1d5db",
                                "borderRadius": "6px",
                                "marginBottom": "16px",
                                "fontSize": "16px",
                                "outline": "none",
                                "boxSizing": "border-box"
                            }}
                        />
                        <input
                            type="password"
                            value={password}
                            onChange={handlePasswordChange}
                            placeholder="Password"
                            style={{
                                "width": "100%",
                                "padding": "12px",
                                "border": "1px solid #d1d5db",
                                "borderRadius": "6px",
                                "marginBottom": "16px",
                                "fontSize": "16px",
                                "outline": "none",
                                "boxSizing": "border-box"
                            }}
                        />
                        {errorDisplay}
                        <button
                            type="submit"
                            style={{
                                "width": "100%",
                                "background": "#3b82f6",
                                "color": "#ffffff",
                                "fontWeight": "600",
                                "padding": "12px",
                                "borderRadius": "6px",
                                "border": "none",
                                "cursor": "pointer",
                                "fontSize": "16px",
                                "transition": "background 0.2s"
                            }}
                        >
                            Login
                        </button>
                    </form>
                    <p
                        style={{
                            "textAlign": "center",
                            "marginTop": "20px",
                            "color": "#6b7280"
                        }}
                    >
                        Need an account? <Link
                            to="/signup"
                            style={{
                                "color": "#3b82f6",
                                "fontWeight": "600",
                                "textDecoration": "none"
                            }}
                        >
                            Sign up
                        </Link>
                    </p>
                </div>
            </div>
        </div>;
    }

    # Signup Page
    def SignupPage() -> any {
        [email, setEmail] = useState("");
        [password, setPassword] = useState("");
        [error, setError] = useState("");
        navigate = useNavigate();

        async def handleSignup(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Please fill in all fields");
                return;
            }
            result = await jacSignup(email, password);
            if result["success"] {
                navigate("/");
            } else {
                setError(result["error"] if result["error"] else "Signup failed");
            }
        }

        def handleEmailChange(e: any) -> None {
            setEmail(e.target.value);
        }

        def handlePasswordChange(e: any) -> None {
            setPassword(e.target.value);
        }

        errorDisplay = None;
        if error {
            errorDisplay = <div
                style={{
                    "color": "#dc2626",
                    "fontSize": "14px",
                    "marginBottom": "12px"
                }}
            >
                {error}
            </div>;
        }

        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6",
                    "display": "flex",
                    "alignItems": "center",
                    "justifyContent": "center",
                    "padding": "16px"
                }}
            >
                <div
                    style={{
                        "background": "#ffffff",
                        "borderRadius": "12px",
                        "boxShadow": "0 4px 6px rgba(0, 0, 0, 0.1)",
                        "padding": "32px",
                        "width": "100%",
                        "maxWidth": "400px"
                    }}
                >
                    <h2
                        style={{
                            "fontSize": "28px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "24px"
                        }}
                    >
                        Sign Up
                    </h2>
                    <form onSubmit={handleSignup}>
                        <input
                            type="email"
                            value={email}
                            onChange={handleEmailChange}
                            placeholder="Email"
                            style={{
                                "width": "100%",
                                "padding": "12px",
                                "border": "1px solid #d1d5db",
                                "borderRadius": "6px",
                                "marginBottom": "16px",
                                "fontSize": "16px",
                                "outline": "none",
                                "boxSizing": "border-box"
                            }}
                        />
                        <input
                            type="password"
                            value={password}
                            onChange={handlePasswordChange}
                            placeholder="Password"
                            style={{
                                "width": "100%",
                                "padding": "12px",
                                "border": "1px solid #d1d5db",
                                "borderRadius": "6px",
                                "marginBottom": "16px",
                                "fontSize": "16px",
                                "outline": "none",
                                "boxSizing": "border-box"
                            }}
                        />
                        {errorDisplay}
                        <button
                            type="submit"
                            style={{
                                "width": "100%",
                                "background": "#3b82f6",
                                "color": "#ffffff",
                                "fontWeight": "600",
                                "padding": "12px",
                                "borderRadius": "6px",
                                "border": "none",
                                "cursor": "pointer",
                                "fontSize": "16px",
                                "transition": "background 0.2s"
                            }}
                        >
                            Sign Up
                        </button>
                    </form>
                    <p
                        style={{
                            "textAlign": "center",
                            "marginTop": "20px",
                            "color": "#6b7280"
                        }}
                    >
                        Have an account? <Link
                            to="/login"
                            style={{
                                "color": "#3b82f6",
                                "fontWeight": "600",
                                "textDecoration": "none"
                            }}
                        >
                            Login
                        </Link>
                    </p>
                </div>
            </div>
        </div>;
    }

    # TopicInput Component
    def TopicInput(props: any) -> any {
        input = props.input;
        setInput = props.setInput;
        addTopic = props.addTopic;

        return <div
            style={{
                "display": "flex",
                "gap": "12px",
                "marginBottom": "24px"
            }}
        >
            <input
                type="text"
                value={input}
                onChange={lambda e: any -> None{ setInput(e.target.value);} }
                onKeyPress={lambda e: any -> None{ if e.key == "Enter" {
                    addTopic();
                }} }
                placeholder="Add a new topic to track..."
                style={{
                    "flex": "1",
                    "padding": "12px",
                    "border": "1px solid #d1d5db",
                    "borderRadius": "6px",
                    "fontSize": "16px",
                    "outline": "none"
                }}
            />
            <button
                onClick={addTopic}
                style={{
                    "background": "#3b82f6",
                    "color": "#ffffff",
                    "fontWeight": "600",
                    "padding": "12px 24px",
                    "borderRadius": "6px",
                    "border": "none",
                    "cursor": "pointer",
                    "transition": "background 0.2s",
                    "whiteSpace": "nowrap"
                }}
            >
                Add Topic
            </button>
        </div>;
    }

    # TopicFilters Component
    def TopicFilters(props: any) -> any {
        filter = props.filter;
        setFilter = props.setFilter;

        return <div
            style={{
                "display": "flex",
                "gap": "12px",
                "marginBottom": "24px"
            }}
        >
            <button
                onClick={lambda -> None{ setFilter("all");} }
                style={{
                    "background": ("#3b82f6" if filter == "all" else "#e5e7eb"),
                    "color": ("#ffffff" if filter == "all" else "#374151"),
                    "fontWeight": "600",
                    "padding": "8px 20px",
                    "borderRadius": "6px",
                    "border": "none",
                    "cursor": "pointer",
                    "transition": "background 0.2s"
                }}
            >
                All
            </button>
            <button
                onClick={lambda -> None{ setFilter("active");} }
                style={{
                    "background": ("#3b82f6" if filter == "active" else "#e5e7eb"),
                    "color": ("#ffffff" if filter == "active" else "#374151"),
                    "fontWeight": "600",
                    "padding": "8px 20px",
                    "borderRadius": "6px",
                    "border": "none",
                    "cursor": "pointer",
                    "transition": "background 0.2s"
                }}
            >
                Active
            </button>
            <button
                onClick={lambda -> None{ setFilter("completed");} }
                style={{
                    "background": ("#3b82f6" if filter == "completed" else "#e5e7eb"),
                    "color": ("#ffffff" if filter == "completed" else "#374151"),
                    "fontWeight": "600",
                    "padding": "8px 20px",
                    "borderRadius": "6px",
                    "border": "none",
                    "cursor": "pointer",
                    "transition": "background 0.2s"
                }}
            >
                Completed
            </button>
        </div>;
    }

    # TopicItem Component
    def TopicItem(props: any) -> any {
        topic = props.topic;
        toggleTopic = props.toggleTopic;
        deleteTopic = props.deleteTopic;

        return <div
            key={topic._jac_id}
            style={{
                "display": "flex",
                "alignItems": "center",
                "gap": "16px",
                "padding": "16px",
                "background": "#ffffff",
                "border": "1px solid #e5e7eb",
                "borderRadius": "8px",
                "marginBottom": "12px",
                "boxShadow": "0 1px 2px rgba(0, 0, 0, 0.05)"
            }}
        >
            <input
                type="checkbox"
                checked={topic.done}
                onChange={lambda -> None{ toggleTopic(topic._jac_id);} }
                style={{
                    "width": "18px",
                    "height": "18px",
                    "cursor": "pointer"
                }}
            />
            <span
                style={{
                    "flex": "1",
                    "color": ("#111827" if not topic.done else "#9ca3af"),
                    "textDecoration": ("none" if not topic.done else "line-through"),
                    "fontSize": "16px"
                }}
            >
                {topic.text}
            </span>
            <button
                onClick={lambda -> None{ deleteTopic(topic._jac_id);} }
                style={{
                    "background": "#ef4444",
                    "color": "#ffffff",
                    "fontWeight": "600",
                    "padding": "6px 12px",
                    "borderRadius": "6px",
                    "border": "none",
                    "cursor": "pointer",
                    "fontSize": "14px",
                    "transition": "background 0.2s"
                }}
            >
                Delete
            </button>
        </div>;
    }

    # TopicList Component
    def TopicList(props: any) -> any {
        filteredTopics = props.filteredTopics;
        toggleTopic = props.toggleTopic;
        deleteTopic = props.deleteTopic;

        if filteredTopics.length == 0 {
            return <div
                style={{
                    "textAlign": "center",
                    "padding": "40px 20px",
                    "color": "#9ca3af"
                }}
            >
                No topics yet. Add one above to start tracking!
            </div>;
        }

        return <div>
            {filteredTopics.map(
                lambda topic: any -> any{ return <TopicItem
                    key={topic._jac_id}
                    topic={topic}
                    toggleTopic={toggleTopic}
                    deleteTopic={deleteTopic}
                />; }
            )}
        </div>;
    }

    # Topics Page
    def TopicsPage() -> any {
        if not jacIsLoggedIn() {
            return <Navigate to="/login" />;
        }

        [topics, setTopics] = useState([]);
        [input, setInput] = useState("");
        [filter, setFilter] = useState("all");

        useEffect(
            lambda -> None{ async def loadTopics() -> None {
                result = root spawn read_topics();
                setTopics(result.reports if result.reports else []);
            } loadTopics();} ,
            []
        );

        async def addTopic() -> None {
            if not input.trim() {
                return;
            }
            result = root spawn create_topic(text=input.trim());
            setTopics(topics.concat([result.reports[0][0]]));
            setInput("");
        }

        async def toggleTopic(id: any) -> None {
            id spawn toggle_topic();
            setTopics(
                topics.map(
                    lambda topic: any -> any{ if topic._jac_id == id {
                        return {
                            "_jac_id": topic._jac_id,
                            "text": topic.text,
                            "done": not topic.done
                        };
                    }return topic; }
                )
            );
        }

        async def deleteTopic(id: any) -> None {
            setTopics(
                topics.filter(lambda topic: any -> bool{ return topic._jac_id != id; } )
            );
        }

        def getFilteredTopics() -> list {
            if filter == "active" {
                return topics.filter(
                    lambda topic: any -> bool{ return not topic.done; }
                );
            } elif filter == "completed" {
                return topics.filter(lambda topic: any -> bool{ return topic.done; } );
            }
            return topics;
        }

        filteredTopics = getFilteredTopics();
        activeCount = topics.filter(
            lambda topic: any -> bool{ return not topic.done; }
        ).length;

        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "900px",
                        "margin": "0 auto",
                        "padding": "40px 16px"
                    }}
                >
                    <h1
                        style={{
                            "fontSize": "36px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "8px"
                        }}
                    >
                        Topics
                    </h1>
                    <p
                        style={{
                            "fontSize": "18px",
                            "color": "#6b7280",
                            "marginBottom": "32px"
                        }}
                    >
                        Track and manage news topics you're interested in.
                    </p>
                    
                    <div
                        style={{
                            "background": "#ffffff",
                            "borderRadius": "12px",
                            "padding": "32px",
                            "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)"
                        }}
                    >
                        <TopicInput
                            input={input}
                            setInput={setInput}
                            addTopic={addTopic}
                        />
                        <TopicFilters
                            filter={filter}
                            setFilter={setFilter}
                        />
                        <TopicList
                            filteredTopics={filteredTopics}
                            toggleTopic={toggleTopic}
                            deleteTopic={deleteTopic}
                        />
                        {(
                            <div
                                style={{
                                    "marginTop": "24px",
                                    "padding": "12px",
                                    "background": "#eff6ff",
                                    "borderRadius": "6px",
                                    "fontSize": "14px",
                                    "color": "#1e40af"
                                }}
                            >
                                <span style={{"fontWeight": "600"}}>{activeCount}</span> {("topic" if activeCount == 1 else "topics")} being tracked
                            </div>
                        )
                        if topics.length > 0
                        else None}
                    </div>
                </div>
            </div>
        </div>;
    }

    # Dashboard Stat Card Component
    def StatCard(props: any) -> any {
        title = props.title;
        value = props.value;
        subtitle = props.subtitle;
        color = props.color;

        return <div
            style={{
                "background": "#ffffff",
                "borderRadius": "12px",
                "padding": "24px",
                "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)",
                "borderLeft": ("4px solid " + color)
            }}
        >
            <h3
                style={{
                    "fontSize": "14px",
                    "fontWeight": "600",
                    "color": "#6b7280",
                    "textTransform": "uppercase",
                    "letterSpacing": "0.05em",
                    "marginBottom": "12px"
                }}
            >
                {title}
            </h3>
            <div
                style={{
                    "fontSize": "36px",
                    "fontWeight": "700",
                    "color": color,
                    "marginBottom": "8px"
                }}
            >
                {value}
            </div>
            <p
                style={{
                    "fontSize": "14px",
                    "color": "#9ca3af"
                }}
            >
                {subtitle}
            </p>
        </div>;
    }

    # Home/Landing Page with Dashboard
    def HomePage() -> any {
        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "1280px",
                        "margin": "0 auto",
                        "padding": "48px 16px"
                    }}
                >
                    <div style={{"textAlign": "center", "marginBottom": "48px"}}>
                        <h1
                            style={{
                                "fontSize": "48px",
                                "fontWeight": "700",
                                "color": "#111827",
                                "marginBottom": "16px"
                            }}
                        >
                            News Curator Dashboard
                        </h1>
                        <p
                            style={{
                                "fontSize": "20px",
                                "color": "#6b7280",
                                "maxWidth": "700px",
                                "margin": "0 auto"
                            }}
                        >
                            Analyze news bias and credibility with AI-powered insights
                        </p>
                    </div>

                    <div
                        style={{
                            "display": "grid",
                            "gridTemplateColumns": "repeat(auto-fit, minmax(250px, 1fr))",
                            "gap": "24px",
                            "marginBottom": "48px"
                        }}
                    >
                        <StatCard
                            title="Total Articles"
                            value="1,247"
                            subtitle="Analyzed this month"
                            color="#3b82f6"
                        />
                        <StatCard
                            title="Credibility Score"
                            value="87%"
                            subtitle="Average across sources"
                            color="#10b981"
                        />
                        <StatCard
                            title="Flagged Articles"
                            value="34"
                            subtitle="Requiring review"
                            color="#f59e0b"
                        />
                        <StatCard
                            title="Bias Categories"
                            value="5"
                            subtitle="Detected this week"
                            color="#8b5cf6"
                        />
                    </div>

                    <div
                        style={{
                            "display": "grid",
                            "gridTemplateColumns": "repeat(auto-fit, minmax(300px, 1fr))",
                            "gap": "24px"
                        }}
                    >
                        <div
                            style={{
                                "background": "#ffffff",
                                "borderRadius": "12px",
                                "padding": "32px",
                                "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)"
                            }}
                        >
                            <div
                                style={{
                                    "fontSize": "32px",
                                    "marginBottom": "16px"
                                }}
                            >
                                📊
                            </div>
                            <h3
                                style={{
                                    "fontSize": "20px",
                                    "fontWeight": "700",
                                    "color": "#111827",
                                    "marginBottom": "12px"
                                }}
                            >
                                Track Sources
                            </h3>
                            <p
                                style={{
                                    "color": "#6b7280",
                                    "marginBottom": "16px"
                                }}
                            >
                                Monitor credibility and bias across multiple news sources in real-time.
                            </p>
                            <Link
                                to="/sources"
                                style={{
                                    "color": "#3b82f6",
                                    "fontWeight": "600",
                                    "textDecoration": "none"
                                }}
                            >
                                View Sources →
                            </Link>
                        </div>

                        <div
                            style={{
                                "background": "#ffffff",
                                "borderRadius": "12px",
                                "padding": "32px",
                                "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)"
                            }}
                        >
                            <div
                                style={{
                                    "fontSize": "32px",
                                    "marginBottom": "16px"
                                }}
                            >
                                🎯
                            </div>
                            <h3
                                style={{
                                    "fontSize": "20px",
                                    "fontWeight": "700",
                                    "color": "#111827",
                                    "marginBottom": "12px"
                                }}
                            >
                                Detect Bias
                            </h3>
                            <p
                                style={{
                                    "color": "#6b7280",
                                    "marginBottom": "16px"
                                }}
                            >
                                Identify political bias and viewpoint patterns in articles automatically.
                            </p>
                            <Link
                                to="/bias-chart"
                                style={{
                                    "color": "#3b82f6",
                                    "fontWeight": "600",
                                    "textDecoration": "none"
                                }}
                            >
                                View Bias Chart →
                            </Link>
                        </div>

                        <div
                            style={{
                                "background": "#ffffff",
                                "borderRadius": "12px",
                                "padding": "32px",
                                "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)"
                            }}
                        >
                            <div
                                style={{
                                    "fontSize": "32px",
                                    "marginBottom": "16px"
                                }}
                            >
                                🤖
                            </div>
                            <h3
                                style={{
                                    "fontSize": "20px",
                                    "fontWeight": "700",
                                    "color": "#111827",
                                    "marginBottom": "12px"
                                }}
                            >
                                AI Analysis
                            </h3>
                            <p
                                style={{
                                    "color": "#6b7280",
                                    "marginBottom": "16px"
                                }}
                            >
                                Leverage advanced AI models for deep content and credibility analysis.
                            </p>
                            <Link
                                to="/ai-analyzer"
                                style={{
                                    "color": "#3b82f6",
                                    "fontWeight": "600",
                                    "textDecoration": "none"
                                }}
                            >
                                Try AI Analyzer →
                            </Link>
                        </div>
                    </div>
                </div>
            </div>
        </div>;
    }

    def SourcesPage() -> any {
        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "1280px",
                        "margin": "0 auto",
                        "padding": "40px 16px"
                    }}
                >
                    <h1
                        style={{
                            "fontSize": "36px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "8px"
                        }}
                    >
                        News Sources
                    </h1>
                    <p
                        style={{
                            "fontSize": "18px",
                            "color": "#6b7280",
                            "marginBottom": "32px"
                        }}
                    >
                        Browse and manage your trusted news sources.
                    </p>
                    
                    <div
                        style={{
                            "background": "#ffffff",
                            "borderRadius": "12px",
                            "padding": "48px",
                            "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)",
                            "textAlign": "center"
                        }}
                    >
                        <p
                            style={{
                                "color": "#9ca3af",
                                "fontSize": "16px"
                            }}
                        >
                            Source management coming soon...
                        </p>
                    </div>
                </div>
            </div>
        </div>;
    }
    
    def ArticlesPage() -> any {
        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "1280px",
                        "margin": "0 auto",
                        "padding": "40px 16px"
                    }}
                >
                    <h1
                        style={{
                            "fontSize": "36px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "8px"
                        }}
                    >
                        Articles
                    </h1>
                    <p
                        style={{
                            "fontSize": "18px",
                            "color": "#6b7280",
                            "marginBottom": "32px"
                        }}
                    >
                        View and analyze news articles from various sources.
                    </p>
                    
                    <div
                        style={{
                            "background": "#ffffff",
                            "borderRadius": "12px",
                            "padding": "48px",
                            "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)",
                            "textAlign": "center"
                        }}
                    >
                        <p
                            style={{
                                "color": "#9ca3af",
                                "fontSize": "16px"
                            }}
                        >
                            Article list coming soon...
                        </p>
                    </div>
                </div>
            </div>
        </div>;
    }
    
    def BiasChartPage() -> any {
        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "1280px",
                        "margin": "0 auto",
                        "padding": "40px 16px"
                    }}
                >
                    <h1
                        style={{
                            "fontSize": "36px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "8px"
                        }}
                    >
                        Bias Chart
                    </h1>
                    <p
                        style={{
                            "fontSize": "18px",
                            "color": "#6b7280",
                            "marginBottom": "32px"
                        }}
                    >
                        Visualize media bias across different sources.
                    </p>
                    
                    <div
                        style={{
                            "background": "#ffffff",
                            "borderRadius": "12px",
                            "padding": "48px",
                            "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)",
                            "textAlign": "center"
                        }}
                    >
                        <p
                            style={{
                                "color": "#9ca3af",
                                "fontSize": "16px"
                            }}
                        >
                            Bias visualization coming soon...
                        </p>
                    </div>
                </div>
            </div>
        </div>;
    }
    
    def AIAnalyzerPage() -> any {
        return <div>
            <Header />
            <div
                style={{
                    "minHeight": "calc(100vh - 64px)",
                    "background": "#f3f4f6"
                }}
            >
                <div
                    style={{
                        "maxWidth": "1280px",
                        "margin": "0 auto",
                        "padding": "40px 16px"
                    }}
                >
                    <h1
                        style={{
                            "fontSize": "36px",
                            "fontWeight": "700",
                            "color": "#111827",
                            "marginBottom": "8px"
                        }}
                    >
                        AI Analyzer
                    </h1>
                    <p
                        style={{
                            "fontSize": "18px",
                            "color": "#6b7280",
                            "marginBottom": "32px"
                        }}
                    >
                        Use AI to analyze article bias and credibility in real-time.
                    </p>
                    
                    <div
                        style={{
                            "background": "#ffffff",
                            "borderRadius": "12px",
                            "padding": "48px",
                            "boxShadow": "0 1px 3px rgba(0, 0, 0, 0.1)",
                            "textAlign": "center"
                        }}
                    >
                        <p
                            style={{
                                "color": "#9ca3af",
                                "fontSize": "16px"
                            }}
                        >
                            AI analyzer coming soon...
                        </p>
                    </div>
                </div>
            </div>
        </div>;
    }

    # Main App with React Router
    def app() -> any {
        return <Router>
            <Routes>
                <Route path="/" element={<HomePage />} />
                <Route path="/sources" element={<SourcesPage />} />
                <Route path="/articles" element={<ArticlesPage />} />
                <Route path="/topics" element={<TopicsPage />} />
                <Route path="/bias-chart" element={<BiasChartPage />} />
                <Route path="/ai-analyzer" element={<AIAnalyzerPage />} />
                <Route path="/login" element={<LoginPage />} />
                <Route path="/signup" element={<SignupPage />} />
            </Routes>
        </Router>;
    }
}