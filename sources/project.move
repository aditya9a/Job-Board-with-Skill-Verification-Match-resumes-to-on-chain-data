module MyModule::JobBoard {
    use aptos_framework::signer;
    use std::vector;
    use std::string::String;

    /// Struct representing a candidate's profile with verified skills
    struct CandidateProfile has store, key {
        skills: vector<String>,     // List of verified skills
        experience_years: u64,      // Years of experience
        match_score: u64,          // Current match score (0-100)
    }

    /// Struct representing a job posting with required skills
    struct JobPosting has store, key {
        required_skills: vector<String>,  // Skills required for the job
        min_experience: u64,             // Minimum experience required
        is_active: bool,                 // Whether job is still open
    }

    /// Function to create a candidate profile with verified skills
    public fun create_candidate_profile(
        candidate: &signer, 
        skills: vector<String>, 
        experience_years: u64
    ) {
        let profile = CandidateProfile {
            skills,
            experience_years,
            match_score: 0,
        };
        move_to(candidate, profile);
    }

    /// Function to match candidate profile with job requirements and calculate score
    public fun match_candidate_to_job(
        candidate_addr: address,
        job_owner: address
    ) acquires CandidateProfile, JobPosting {
        let candidate_profile = borrow_global_mut<CandidateProfile>(candidate_addr);
        let job_posting = borrow_global<JobPosting>(job_owner);
        
        // Calculate match score based on skills overlap and experience
        let matching_skills = 0;
        let required_skills_count = vector::length(&job_posting.required_skills);
        
        // Count matching skills
        let i = 0;
        while (i < vector::length(&candidate_profile.skills)) {
            if (vector::contains(&job_posting.required_skills, vector::borrow(&candidate_profile.skills, i))) {
                matching_skills = matching_skills + 1;
            };
            i = i + 1;
        };
        
        // Calculate match score (skills match weight: 70%, experience weight: 30%)
        let skill_score = (matching_skills * 70) / required_skills_count;
        let exp_score = if (candidate_profile.experience_years >= job_posting.min_experience) { 30 } else { 0 };
        
        candidate_profile.match_score = skill_score + exp_score;
    }
}