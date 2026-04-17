class FeedSummaryBuilder {
  const FeedSummaryBuilder._();

  static String todoCreated({
    required String title,
    required bool isPartnerTask,
  }) {
    if (isPartnerTask) {
      return '你给 TA 新增了待办：$title';
    }
    return '你新增了待办：$title';
  }

  static String todoCompleted({required String title}) {
    return '你完成了待办：$title';
  }

  static String songReviewAdded({required String songName}) {
    return '你给《$songName》写了新的评分';
  }

  static String songReviewUpdated({required String songName}) {
    return '你更新了《$songName》的短评';
  }

  static String courseCreated({required String title}) {
    return '你添加了课程：$title';
  }

  static String courseUpdated({required String title}) {
    return '你修改了课程：$title';
  }
}
