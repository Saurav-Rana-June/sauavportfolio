import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:saurav_portfolio/data/models/portfolio/experience.model.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/data/models/portfolio/project.model.dart';

class ContactSubmissionResult {
  final bool isSuccess;
  final String message;
  final bool needsActivation;

  const ContactSubmissionResult({
    required this.isSuccess,
    required this.message,
    this.needsActivation = false,
  });
}

class PortfolioService {
  PortfolioService._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Referer': 'https://saurav-rana-june.github.io/',
        'Origin': 'https://saurav-rana-june.github.io',
      },
    ),
  );

  static Future<ProfileModel> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return ProfileModel(
      name: 'Saurav Rana',
      title: 'Senior Flutter Developer',
      bio:
          'I am a passionate Senior Flutter Developer with 3+ years of experience specializing in building '
          'high-performance, pixel-perfect, and cross-platform applications. My core expertise lies in '
          'implementing Clean Architecture, robust state management, and elegant UI/UX design patterns.\n\n'
          'I love bridging the gap between design and code, crafting seamless user interfaces that delight. '
          'Currently, I am expanding my skill set with backend technologies like FastAPI to build robust, '
          'end-to-end applications that are both scalable and efficient.',
      email: 'sauravsevenjune@gmail.com',
      location: 'Rishikesh, Uttarakhand, India',
      skills: const [
        'Flutter',
        'Dart',
        'GetX',
        'Clean Architecture',
        'Firebase',
        'REST APIs',
        'Web',
        'System Design',
      ],
      githubUrl: 'https://github.com/Saurav-Rana-June',
      linkedInUrl: 'https://www.linkedin.com/in/saurav-rana-841106258',
      resumeUrl: 'assets/cv/SAURAV_RANA_RESUME_01.pdf',
    );
  }

  static Future<List<ProjectModel>> fetchProjects() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _seedProjects;
  }

  static Future<ProjectModel?> fetchProjectById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    try {
      return _seedProjects.firstWhere((project) => project.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<ContactSubmissionResult> submitContactForm({
    required String name,
    required String email,
    required String message,
  }) async {
    try {
      final response = await _dio.post(
        'https://formsubmit.co/ajax/sauravsevenjune@gmail.com',
        data: {
          'name': name,
          'email': email,
          '_replyto': email,
          'message': message,
          '_subject': 'Portfolio Inquiry from $name',
          '_template': 'table',
          '_captcha': 'false',
        },
      );

      dynamic data = response.data;
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {}
      }

      if (data is Map) {
        final successVal = data['success'];
        final isSuccess =
            successVal == true ||
            successVal == 'true' ||
            successVal == 1 ||
            successVal == '1';
        final msg = data['message']?.toString() ?? '';

        if (isSuccess) {
          return ContactSubmissionResult(
            isSuccess: true,
            message: msg.isNotEmpty ? msg : 'Message sent successfully!',
          );
        } else {
          final isActivation =
              msg.toLowerCase().contains('activation') ||
              msg.toLowerCase().contains('activate');
          return ContactSubmissionResult(
            isSuccess: false,
            message: msg.isNotEmpty ? msg : 'Could not send message.',
            needsActivation: isActivation,
          );
        }
      }

      if (response.statusCode == 200) {
        return const ContactSubmissionResult(
          isSuccess: true,
          message: 'Message sent successfully!',
        );
      }

      return ContactSubmissionResult(
        isSuccess: false,
        message: 'Submission failed (status: ${response.statusCode})',
      );
    } on DioException catch (dioError) {
      String errorMsg = 'Network error: please check your connection.';
      final respData = dioError.response?.data;
      if (respData is Map && respData['message'] != null) {
        errorMsg = respData['message'].toString();
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMsg = dioError.message!;
      }
      return ContactSubmissionResult(isSuccess: false, message: errorMsg);
    } catch (e) {
      return ContactSubmissionResult(
        isSuccess: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  static final List<ProjectModel> _seedProjects = [
    ProjectModel(
      id: '1',
      title: 'Schoolbox',
      subtitle: 'Mobile App · Food & Logistics',
      description:
          'SchoolBox – Fresh, Delicious Tiffins Delivered Daily. '
          'The Smart Lunchbox Solution for Busy Families! '
          'Make school mornings simpler with SchoolBox. Skip the daily hassle of deciding what to pack, planning meals, and preparing lunchboxes. '
          'We deliver fresh, nutritious, and delicious tiffins right to your doorstep, ensuring your child enjoys a balanced meal every day. '
          'With SchoolBox, you can save time, reduce morning stress, and focus on what matters most—spending quality time with your family while we take care of the lunchbox.',
      techStack:
          'Flutter, BLoC, PHP Laravel, Playstore AppStore, Razorpay, Firebase Cloud Messaging',
      tags: const [
        'Flutter',
        'BLoC',
        'PHP Laravel',
        'Playstore',
        'AppStore',
        'Razorpay SDK',
        'FCM',
      ],
      imageUrl: 'assets/images/schoolbox/app_logo.png',
      liveUrl: '#',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/schoolbox/feature graphic.png',
      playStoreUrl:
          'https://play.google.com/store/apps/details?id=com.schoolbox.schoolbox',
      appStoreUrl:
          'https://apps.apple.com/in/app/schoolbox-doorstep-lunchbox/id6754038198',
      screenshots: const [
        'assets/images/schoolbox/ss_1.png',
        'assets/images/schoolbox/ss_2.png',
        'assets/images/schoolbox/ss_3.png',
        'assets/images/schoolbox/ss_4.png',
        'assets/images/schoolbox/ss_5.png',
        'assets/images/schoolbox/ss_6.png',
        'assets/images/schoolbox/ss_7.png',
        'assets/images/schoolbox/ss_8.png',
        'assets/images/schoolbox/ss_9.png',
        'assets/images/schoolbox/ss_10.png',
        'assets/images/schoolbox/ss_11.png',
      ],
      features: const [
        'Fresh, Delicious Tiffins Delivered Daily: High quality, nutritious lunchboxes delivered directly to your doorstep.',
        'The Smart Lunchbox Solution for Busy Families: Takes care of daily meal planning and food prep to save you time.',
        'Stress-Free Mornings: Skip the morning rush of deciding what to pack and preparing school meals.',
        'Balanced & Nutritious Meals: Ensures children enjoy healthy, tasty, and well-rounded meals every single day.',
      ],
    ),
    ProjectModel(
      id: '2',
      title: 'Mentora',
      subtitle: 'Mobile App · Mental Wellness',
      description:
          'Mentora – Your Path to Well-being. '
          'A comprehensive mental health and mindfulness mobile application designed to help users manage stress, build healthy habits, and improve emotional wellness. '
          'Features intelligent daily mood tracking, personalized growth analytics, guided meditation and breathing exercises with audio playback, an empathetic AI-powered companion (Mentora AI) for mental well-being support, and seamless 1-on-1 session scheduling with licensed clinical psychologists.',
      techStack:
          'Flutter, Dart, GetX, Clean Architecture, AI Assistant API, Audio Streaming, Data Visualization',
      tags: const [
        'Flutter',
        'Dart',
        'GetX',
        'Clean Architecture',
        'AI Assistant',
        'Audio Streaming',
        'Mindfulness',
      ],
      imageUrl: 'assets/images/mentora/app_logo.png',
      liveUrl: '#',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/mentora/feature graphic.png',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: true,
      screenshots: const [
        'assets/images/mentora/ss_1.png',
        'assets/images/mentora/ss_2.png',
        'assets/images/mentora/ss_3.png',
        'assets/images/mentora/ss_4.png',
        'assets/images/mentora/ss_5.png',
        'assets/images/mentora/ss_6.png',
        'assets/images/mentora/ss_7.png',
        'assets/images/mentora/ss_8.png',
        'assets/images/mentora/ss_9.png',
        'assets/images/mentora/ss_10.png',
        'assets/images/mentora/ss_11.png',
        'assets/images/mentora/ss_12.png',
        'assets/images/mentora/ss_13.png',
        'assets/images/mentora/ss_14.png',
        'assets/images/mentora/ss_15.png',
        'assets/images/mentora/ss_16.png',
        'assets/images/mentora/ss_17.png',
        'assets/images/mentora/ss_18.png',
        'assets/images/mentora/ss_19.png',
      ],
      features: const [
        'Daily Mood Tracking & Check-ins: Log emotions, track active streaks, monitor weekly mood trends, and identify wellness triggers.',
        'Mentora AI Mental Health Companion: A safe conversational space powered by AI to provide immediate support, guidance, and stress relief exercises.',
        'Guided Meditation & Audio Tracks: Curated audio sessions for Morning Clarity, Deep Restful Sleep, Stress Relief, and focused breathing with real-time player controls.',
        'Personalized Growth Insights: Detailed radar and progress metrics measuring mental health, mindfulness, relationships, and self-awareness.',
        '1-on-1 Professional Therapy Sessions: Integrated scheduling and direct voice/video call session management with clinical psychologists.',
        'Sleep & Breathing Exercises: Interactive relaxation timers, guided sleep routines, and daily journaling to foster lasting well-being habits.',
      ],
    ),
    ProjectModel(
      id: '3',
      title: 'Mentora CMS',
      subtitle: 'Web Platform · Admin Suite',
      description:
          'Mentora CMS – Administrative Control Center & Content Management Suite for the Mentora Ecosystem. '
          'A modern, high-performance, and fully responsive administrative web platform built with Flutter to manage all platform operations, mental health content, audio streaming libraries, and practitioner registries. '
          'Features comprehensive real-time dashboard analytics, guided meditation session curation with audio duration and category tagging, customizable sleep soundscapes and ambient audio track manager, interactive breathwork pattern editor (cycle timings: inhale/hold/exhale), dynamic daily mindfulness journaling prompt scheduler, platform diagnostics, dual Light/Dark theme support, and enterprise role-based access control (RBAC).',
      techStack:
          'Flutter Web, Dart, GetX, Clean Architecture, REST API Gateway, Responsive Web Design, Audio Asset Management, Role-Based Access Control (RBAC), Theme Switching (Light/Dark)',
      tags: const [
        'Flutter Web',
        'GetX',
        'Clean Architecture',
        'REST API',
        'Responsive UI',
        'Admin CMS',
        'Audio Management',
        'Light/Dark Theme',
      ],
      imageUrl: 'assets/images/mentora_cms/app_logo.png',
      liveUrl: 'https://saurav-rana-june.github.io/mentora/',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/mentora_cms/feature graphic.png',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: true,
      screenshots: const [
        'assets/images/mentora_cms/Screenshot 2026-10-04 214632.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214750.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214836.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214855.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214911.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214922.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214938.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 214955.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 215005.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 215023.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 215034.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 215044.png',
        'assets/images/mentora_cms/Screenshot 2026-10-04 215054.png',
      ],
      features: const [
        '⚡ Responsive Admin Console: Fully responsive layout adapting effortlessly across widescreen desktop monitors, laptops, and tablets.',
        '📊 Real-Time Dashboard Overview: Instant operational visibility into active users, audio libraries, verified therapy doctors, and module health.',
        '🧘 Guided Meditations Management: Publish, categorize, and organize mindfulness audio tracks, duration meters, and featured meditation playlists.',
        '🌙 Sleep & Ambient Soundscapes: Centralized catalog for nature audio, soothing sleep music, and bedtime story narrations.',
        '🫁 Breathwork Technique Editor: Fine-tune inhale, hold, and exhale durations with real-time cycle calculation for Box Breathing, 4-7-8, and custom patterns.',
        '📝 Daily Journaling Prompt Scheduler: Manage and publish reflective daily journaling prompts presented to users in their mindfulness log.',
        '🌓 Seamless Theme Switcher: Built-in instant switching between dark and light themes with custom curated color palettes.',
        '🔐 Secure Role-Based Access & Diagnostics: 256-bit encrypted authentication, REST API status monitor, environment switching, and super admin privileges.',
      ],
    ),
    ProjectModel(
      id: '4',
      title: 'Pub Meme',
      subtitle: 'Mobile App · Creative Studio',
      description:
          'Welcome to Pub Meme, the ultimate social hub for meme creators, humor enthusiasts, and trendsetters! '
          'Build, generate, and share memes using built-in AI tools and an active social community.',
      techStack: 'Flutter, GetX, FastAPI, Replicate API, ImgFlip, ImageKit',
      tags: const [
        'Flutter',
        'GetX',
        'FastAPI',
        'Replicate API',
        'ImgFlip',
        'ImageKit',
      ],
      imageUrl: 'assets/images/pubmeme/app_logo.png',
      liveUrl: '#',
      githubUrl: '#',
      bannerAsset: 'assets/images/pubmeme/feature graphic.jpg',
      playStoreUrl:
          'https://drive.google.com/file/d/1J3bX0hr6vcCzpXOwSl5fderBbMR5cU3H/view?usp=drive_link',
      appStoreUrl: '#',
      isInDevelopment: false,
      screenshots: const [
        'assets/images/pubmeme/ss_1.png',
        'assets/images/pubmeme/ss_2.png',
        'assets/images/pubmeme/ss_3.png',
        'assets/images/pubmeme/ss_4.png',
        'assets/images/pubmeme/ss_5.png',
        'assets/images/pubmeme/ss_6.png',
      ],
      features: const [
        'AI-Powered Meme & Image Generation: Describe what you want and generate custom meme templates and images in seconds using advanced AI tools.',
        'Smart AI Captioning: Generate hilarious, witty, and contextual meme text instantly with our smart caption assistant.',
        'Dedicated Social Meme Feed: Share memes, follow creators, browse trending feeds, and stay engaged with a lively community.',
        'Explore by Categories & Tags: Easily browse memes organized by categories like tech humor, daily struggles, gaming, and pop culture.',
        'Build Your Creator Profile: Customize your profile with a name and picture, keep track of your posts, and grow your audience.',
        'Fast Sharing & Downloads: Download memes instantly or share them directly on WhatsApp, Instagram, Telegram, and other platforms.',
        'Safe, Secure & Built for You: Secure auth, optimized ImageKit rendering, and full user control over account and data privacy.',
      ],
    ),
    ProjectModel(
      id: '7',
      title: 'FindnSeekh',
      subtitle: 'Web Platform · EdTech Discovery',
      description:
          'FindnSeekh — Discover Skills. Find Your Teacher. '
          'A modern marketplace web platform that connects learners with skilled teachers and coaches nearby or online. '
          'Browse categories from music and dance to photography, fitness, cooking, and technology; search by city or keyword; '
          'and explore how peer-to-peer skill discovery works with a clean, trust-focused experience for students and mentors.',
      techStack:
          'Flutter Web, Dart, GetX, Clean Architecture, REST API, Responsive Web Design, Location-Aware Discovery',
      tags: const [
        'Flutter Web',
        'GetX',
        'Clean Architecture',
        'Responsive UI',
        'Marketplace',
        'EdTech',
      ],
      imageUrl: 'assets/images/findnseekh/apple-touch-icon.png',
      liveUrl: 'https://saurav-rana-june.github.io/findnseekh-frontend/',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/findnseekh/feature_graphic.png',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: true,
      screenshots: const [
        'assets/images/findnseekh/ss_1.png',
        'assets/images/findnseekh/ss_2.png',
        'assets/images/findnseekh/ss_3.png',
        'assets/images/findnseekh/ss_4.png',
        'assets/images/findnseekh/ss_5.png',
        'assets/images/findnseekh/ss_6.png',
        'assets/images/findnseekh/ss_7.png',
        'assets/images/findnseekh/ss_8.png',
      ],
      features: const [
        'Skill Discovery Homepage: Hero search for city or area plus keywords (guitar, yoga, Python) with popular category shortcuts.',
        'Explore Skills Catalog: Responsive category grid across music, dance, photography, art, fitness, cooking, tech, and languages.',
        'Teacher & Mentor Matching: Profiles and flows designed to surface instructors near you or online.',
        'Become a Teacher: Onboarding path for instructors to list skills and join the platform.',
        'Trust-First UI: Light, accessible layout with clear navigation, auth entry points, and consistent brand identity.',
        'Fully Responsive Web: Optimized layouts from mobile through desktop for discovery and browsing flows.',
      ],
    ),
    ProjectModel(
      id: '8',
      title: 'Subsyra',
      subtitle: 'Web Platform · Billing SaaS',
      description:
          'Subsyra — Subscription billing, on autopilot. '
          'A subscription and recurring-billing management platform for plans, renewals, GST invoicing, '
          'payment recovery, and revenue analytics in one dashboard. '
          'Track MRR, active subscriptions, churn, and overdue invoices while managing customers, '
          'plans, and payments with Razorpay and Stripe integrations.',
      techStack:
          'Flutter Web, Dart, GetX, Clean Architecture, REST API, Razorpay, Stripe, Subscription Billing, Analytics',
      tags: const [
        'Flutter Web',
        'GetX',
        'Clean Architecture',
        'Admin CMS',
        'Razorpay',
        'Stripe',
        'SaaS',
      ],
      imageUrl: 'assets/images/subsyra/Frame 44.png',
      liveUrl: 'https://saurav-rana-june.github.io/subsyra/#/dashboard',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/subsyra/feature_graphic.png',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: true,
      screenshots: const [
        'assets/images/subsyra/ss_1.png',
        'assets/images/subsyra/ss_2.png',
        'assets/images/subsyra/ss_3.png',
        'assets/images/subsyra/ss_4.png',
        'assets/images/subsyra/ss_5.png',
        'assets/images/subsyra/ss_6.png',
        'assets/images/subsyra/ss_7.png',
        'assets/images/subsyra/ss_8.png',
        'assets/images/subsyra/ss_9.png',
        'assets/images/subsyra/ss_10.png',
        'assets/images/subsyra/ss_11.png',
        'assets/images/subsyra/ss_12.png',
        'assets/images/subsyra/ss_13.png',
      ],
      features: const [
        'Unified Billing Dashboard: MRR, active subscriptions, churn rate, and overdue invoices at a glance.',
        'Subscription Lifecycle: Manage renewals, trials, past-due, and cancelled states with customer-level visibility.',
        'Plans & Pricing: Configure recurring plans and pricing tiers from a dedicated admin workspace.',
        'Invoicing & GST: Generate and track invoices with tax-ready billing workflows.',
        'Payment Recovery: Monitor failed payments and recovery flows with Razorpay and Stripe integrations.',
        'Revenue Analytics: Performance charts and subscription status breakdowns for data-driven decisions.',
      ],
    ),
    ProjectModel(
      id: '6',
      title: 'ScenarioKit Flutter',
      subtitle: 'Flutter Package · Developer Tools',
      description:
          'ScenarioKit Flutter (v0.2.5) is an open-source, debug-only developer toolkit for Flutter that unifies UI state previews and in-app functional testing. '
          'Preview any UI state (loading, empty, error, offline) from a draggable floating overlay panel on your live app, execute declarative tap/type/assert test steps in-app, '
          'capture screenshots, and export standalone JSON/HTML reports. Run identical test suites in CI using ScenarioTestHarness with zero mandatory dependencies.',
      techStack:
          'Flutter SDK, Dart, Pub.dev Package, In-App Overlay, Declarative Testing, CI/CD Test Harness, JSON/HTML Reports',
      tags: const [
        'Flutter',
        'Dart',
        'Pub.dev',
        'Open Source',
        'Widget Testing',
        'DevTools',
        'CI/CD',
      ],
      imageUrl: 'assets/images/logo.svg',
      liveUrl: 'https://pub.dev/packages/scenario_kit_flutter',
      githubUrl: '#',
      showCode: false,
      bannerAsset: 'assets/images/logo.svg',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: false,
      scrollToTopOnClick: false,
      features: const [
        '🎛️ UI State Scenarios: Register UI states once; switch seamlessly from a draggable floating panel with instant search, grouping, and live preview.',
        '📱 Live Overlay on Production App: Inspect and interact with production screens while flipping states using state adapters for Bloc, Riverpod, and clean state architectures.',
        '🧪 In-App Interactive Test Mode: Declarative tap, type, and assert steps running directly on the live UI with Run Selected and Run All controls.',
        '📊 Standalone HTML & JSON Reports: Generates step execution traces, visual screenshot diffs, and exportable reports to share with QA and product teams.',
        '⚡ Exact Same Tests in CI: Import testing.dart to run identical test suites with ScenarioTestHarness inside standard flutter test in CI pipelines.',
        '📦 Pure Flutter SDK Architecture: Built with zero mandatory third-party dependencies; fully debug-only (kDebugMode default) for zero release footprint.',
        '🚀 Complete Pub.dev Lifecycle: Engineered with strict semver discipline, multi-runtime API design (scenario_kit_flutter vs testing.dart), and production package layout.',
      ],
    ),
    ProjectModel(
      id: '5',
      title: 'My Portfolio',
      subtitle: 'Web App · Personal Portfolio',
      description:
          'A modern, high-performance personal portfolio website built with Flutter Web and Clean Architecture. '
          'Features responsive design across mobile, tablet, and desktop, smooth animations, interactive UI components, '
          'dark futuristic theme, and direct contact integration.',
      techStack: 'Flutter Web, Dart, GetX, Clean Architecture, Responsive UI',
      tags: const [
        'Flutter Web',
        'Dart',
        'GetX',
        'Clean Architecture',
        'Responsive UI',
      ],
      imageUrl: 'assets/images/logo.svg',
      liveUrl: '#',
      githubUrl: 'https://github.com/Saurav-Rana-June/sauavportfolio.git',
      showCode: true,
      bannerAsset: 'assets/images/logo.svg',
      playStoreUrl: '#',
      appStoreUrl: '#',
      isInDevelopment: false,
      scrollToTopOnClick: true,
      features: const [
        '⚡ Responsive & Adaptive Design: Pixel-perfect, fluid layouts optimized for Desktop, Tablet, and Mobile devices.',
        '🎨 Modern Dark Glassmorphism UI: Custom cyberpunk/futuristic aesthetic with animated glowing border flows and micro-interactions.',
        '🏗️ Clean Architecture & Modular State Management: Well-structured separation using GetX controllers, bindings, and services.',
        '📬 Direct Contact Integration: FormSubmit API integration with instant feedback and active status alerts.',
      ],
    ),
  ];

  static Future<List<ExperienceModel>> fetchExperiences() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _seedExperiences;
  }

  static final List<ExperienceModel> _seedExperiences = [
    ExperienceModel(
      id: '1',
      role: 'Flutter Developer',
      company: 'EkoDemy',
      period: 'Apr 2025 — Present',
      location: 'Remote',
      description:
          'Developing and maintaining high-quality mobile applications with Flutter. '
          'Working in a remote, collaborative environment to deliver scalable software features.',
      isRemote: true,
      skills: const ['iOS', 'Flutter', 'Dart', 'GetX', 'Git'],
    ),
    ExperienceModel(
      id: '2',
      role: 'Junior Flutter Developer',
      company: 'Qwetzal Technologies Pvt. Ltd.',
      period: 'Mar 2024 — Mar 2025',
      location: 'Raipur, Uttarakhand, India',
      description:
          'Worked as a Junior Flutter Developer on Travel & Hospitality products. '
          'Responsible for implementing responsive user interfaces, modular components, and API integrations.',
      isRemote: false,
      skills: const [
        'Flutter',
        'REST APIs',
        'Firebase',
        'State Management',
        'Git',
        'Agile',
      ],
    ),
    ExperienceModel(
      id: '3',
      role: 'Web & App Designer',
      company: 'Freelance',
      period: '2023 — 2024',
      location: '',
      description:
          'Worked as a freelance designer on websites and mobile apps, '
          'creating user interfaces in Figma.',
      skills: const ['Figma', 'UI/UX', 'Web Design', 'App Design'],
    ),
  ];
}
