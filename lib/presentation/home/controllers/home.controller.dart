import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:saurav_portfolio/controllers/global.controller.dart';
import 'package:saurav_portfolio/data/enums/snackbar_enum.dart';
import 'package:saurav_portfolio/data/models/portfolio/experience.model.dart';
import 'package:saurav_portfolio/data/models/portfolio/project.model.dart';
import 'package:saurav_portfolio/data/services/portfolio_service.dart';
import 'package:saurav_portfolio/data/utils/app_utils.dart';
import 'package:saurav_portfolio/data/utils/download_helper/download_helper.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'package:saurav_portfolio/widgets/layout/portfolio_nav_section.dart';

class HomeController extends GetxController {
  final log = Logger();
  final globalController = Get.find<GlobalController>();

  RxBool isLoading = true.obs;
  RxBool isHeroLogoDocked = false.obs;
  RxBool isSubmitting = false.obs;
  RxList<ProjectModel> projects = <ProjectModel>[].obs;
  RxList<ExperienceModel> experiences = <ExperienceModel>[].obs;
  Rx<PortfolioNavSection> activeNavSection = PortfolioNavSection.home.obs;

  final ScrollController scrollController = ScrollController();
  final GlobalKey heroCentralLogoKey = GlobalKey();
  final GlobalKey spinnerCentralLogoKey = GlobalKey();
  final GlobalKey aboutSectionKey = GlobalKey();
  final GlobalKey experienceSectionKey = GlobalKey();
  final GlobalKey skillsSectionKey = GlobalKey();
  final GlobalKey projectsSectionKey = GlobalKey();
  final GlobalKey contactSectionKey = GlobalKey();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final GlobalKey<FormState> contactFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_syncActiveNavSection);
    loadHomeData();
  }

  @override
  void onClose() {
    scrollController.removeListener(_syncActiveNavSection);
    nameController.dispose();
    emailController.dispose();
    messageController.dispose();

    final scroll = scrollController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scroll.dispose();
    });
    super.onClose();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    try {
      final profile = await PortfolioService.fetchProfile();
      final allProjects = await PortfolioService.fetchProjects();
      final allExperiences = await PortfolioService.fetchExperiences();
      globalController.setProfile(profile);
      projects.assignAll(allProjects);
      experiences.assignAll(allExperiences);
    } catch (error) {
      log.e('loadHomeData failed: $error');
      AppUtils.snackbar('Failed!', error.toString(), SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitContactForm() async {
    if (!(contactFormKey.currentState?.validate() ?? false)) return;
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    try {
      final result = await PortfolioService.submitContactForm(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        message: messageController.text.trim(),
      );

      if (result.isSuccess) {
        AppUtils.snackbar(
          'Success',
          'Message sent successfully! I will get back to you shortly.',
          SnackBarType.success,
        );
        nameController.clear();
        emailController.clear();
        messageController.clear();
      } else if (result.needsActivation) {
        AppUtils.snackbar(
          'Activation Required',
          'FormSubmit sent an activation email to sauravsevenjune@gmail.com. Please click "Activate Form" in your email inbox to enable submissions.',
          SnackBarType.warning,
        );
      } else {
        AppUtils.snackbar(
          'Failed',
          result.message.isNotEmpty
              ? result.message
              : 'Could not send message. Please reach out directly at sauravsevenjune@gmail.com',
          SnackBarType.error,
        );
      }
    } catch (error) {
      log.e('submitContactForm failed: $error');
      AppUtils.snackbar('Failed!', error.toString(), SnackBarType.error);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> openProject(ProjectModel project) async {
    if (project.id == '6' ||
        (project.liveUrl != null && project.liveUrl!.contains('pub.dev'))) {
      openExternalLink(project.liveUrl);
      return;
    }
    if (project.scrollToTopOnClick ||
        project.title.toLowerCase() == 'my portfolio' ||
        project.id == '5') {
      scrollToTop();
      return;
    }
    Get.toNamed('/project/${project.id}', arguments: project);
  }

  Future<void> openExternalLink(String? url) async {
    if (url == null || url.isEmpty || url == '#') {
      AppUtils.snackbar(
        'Coming soon',
        'Link will be available shortly.',
        SnackBarType.info,
      );
      return;
    }
    try {
      if (url.startsWith('mailto:')) {
        await launchUrlString(url);
        return;
      }
      if (await canLaunchUrlString(url)) {
        await launchUrlString(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrlString(url);
      }
    } catch (e) {
      log.e('openExternalLink failed: $e');
      AppUtils.snackbar(
        'Could not open link',
        'Unable to open $url',
        SnackBarType.error,
      );
    }
  }

  Future<void> downloadCv() async {
    try {
      const assetPath = 'assets/cv/SAURAV_RANA_RESUME_01.pdf';
      await FileDownloader.downloadAsset(
        assetPath,
        fileName: 'SAURAV_RANA_RESUME_01.pdf',
      );
      AppUtils.snackbar(
        'Downloading CV',
        'Resume download initiated.',
        SnackBarType.success,
      );
    } catch (error) {
      log.e('downloadCv failed: $error');
      AppUtils.snackbar(
        'Download Failed',
        'Could not download resume. Please try again.',
        SnackBarType.error,
      );
    }
  }

  void scrollToTop() {
    activeNavSection.value = PortfolioNavSection.home;
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void scrollToSection(GlobalKey key, PortfolioNavSection section) {
    activeNavSection.value = section;
    final context = key.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: 0.08,
    );
  }

  /// Scrolls to the section that backs a navbar entry.
  void scrollToNavSection(PortfolioNavSection section) {
    final key = switch (section) {
      PortfolioNavSection.home => null,
      PortfolioNavSection.about => aboutSectionKey,
      PortfolioNavSection.experience => experienceSectionKey,
      PortfolioNavSection.skills => skillsSectionKey,
      PortfolioNavSection.projects => projectsSectionKey,
      PortfolioNavSection.contact => contactSectionKey,
    };
    if (key == null) {
      scrollToTop();
    } else {
      scrollToSection(key, section);
    }
  }

  void _syncActiveNavSection() {
    if (!scrollController.hasClients) return;

    final viewportLine = scrollController.offset + 140;
    final sections = <(PortfolioNavSection, GlobalKey)>[
      (PortfolioNavSection.contact, contactSectionKey),
      (PortfolioNavSection.projects, projectsSectionKey),
      (PortfolioNavSection.skills, skillsSectionKey),
      (PortfolioNavSection.experience, experienceSectionKey),
      (PortfolioNavSection.about, aboutSectionKey),
    ];

    for (final (section, key) in sections) {
      final offset = _sectionScrollOffset(key);
      if (viewportLine >= offset) {
        if (activeNavSection.value != section) {
          activeNavSection.value = section;
        }
        return;
      }
    }

    if (activeNavSection.value != PortfolioNavSection.home) {
      activeNavSection.value = PortfolioNavSection.home;
    }
  }

  double _sectionScrollOffset(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return double.infinity;

    final renderObject = context.findRenderObject();
    if (renderObject == null) return double.infinity;

    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    if (viewport == null) return double.infinity;

    final reveal = viewport.getOffsetToReveal(renderObject, 0);
    return reveal.offset;
  }
}
