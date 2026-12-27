export const categories = [
 {slug:"science-nature",title:"Science & Nature",description:"Understand the natural world, from tiny particles to distant galaxies.",tone:"sage"},
 {slug:"technology",title:"Technology & Computing",description:"Explore the systems and ideas shaping our digital world.",tone:"blue"},
 {slug:"mathematics",title:"Mathematics & Logic",description:"Build clear thinking through numbers, patterns and proof.",tone:"sand"},
 {slug:"history",title:"History & Civilization",description:"Discover the people, events and ideas that shaped societies.",tone:"clay"},
 {slug:"geography",title:"Geography & World Studies",description:"Explore places, environments, people and cultures.",tone:"blue"},
 {slug:"business",title:"Business & Finance",description:"Understand markets, organizations, money and entrepreneurship.",tone:"sand"},
 {slug:"creativity",title:"Creativity & Arts",description:"Explore design, visual culture, storytelling and creative practice.",tone:"rose"},
 {slug:"personal-development",title:"Personal Development",description:"Develop communication, judgment, focus and lifelong learning habits.",tone:"sage"},
 {slug:"languages",title:"Languages & Literature",description:"Explore languages, literature, grammar and expression.",tone:"sand"},
 {slug:"health-wellness",title:"Health & Wellbeing",description:"Build an informed understanding of health and everyday wellbeing.",tone:"rose"},
 {slug:"environment",title:"Environment & Sustainability",description:"Learn about ecosystems, climate, energy and our shared future.",tone:"sage"},
 {slug:"engineering",title:"Engineering & Applied Knowledge",description:"Discover how scientific ideas become practical systems and technologies.",tone:"blue"}
] as const;

export const articles = [
 {slug:"how-does-the-internet-work",category:"Technology",title:"How does the internet actually work?",excerpt:"A clear introduction to networks, packets, servers and the infrastructure connecting the world.",minutes:8},
 {slug:"why-the-sky-changes-colour",category:"Science",title:"Why does the sky change colour?",excerpt:"Explore light, the atmosphere and the science behind the colours we see every day.",minutes:6},
 {slug:"what-is-compound-interest",category:"Business & Finance",title:"The idea behind compound interest",excerpt:"Understand how growth builds on previous growth, with simple examples and practical context.",minutes:7}
] as const;