set_option maxRecDepth 10000
-- 商法 本則の参照構造 - 自動生成
-- law_id: 132AC0000000048
-- revision: 132AC0000000048_20261202_508AC0000000090
-- 相対参照・附則・準用の意味論は証明対象外

structure ArticleId where
  num : Nat
  branch : Nat  -- 0 = 枝番なし
  deriving Repr, DecidableEq

structure ParaCount where
  article : ArticleId
  count : Nat
  deriving Repr, DecidableEq

structure ItemCount where
  article : ArticleId
  para : Nat
  count : Nat
  deriving Repr, DecidableEq

structure Ref where
  src : ArticleId
  srcPara : Nat
  dst : ArticleId
  dstPara : Nat  -- 0 = 項の指定なし
  dstItem : Nat  -- 0 = 号の指定なし
  deriving Repr, DecidableEq

def aid (num branch : Nat) : ArticleId :=
  { num := num, branch := branch }

def pc (num branch count : Nat) : ParaCount :=
  { article := aid num branch, count := count }

def ic (num branch para count : Nat) : ItemCount :=
  { article := aid num branch, para := para, count := count }

def mkRef (srcNum srcBranch srcPara dstNum dstBranch dstPara dstItem : Nat) : Ref :=
  { src := aid srcNum srcBranch,
    srcPara := srcPara,
    dst := aid dstNum dstBranch,
    dstPara := dstPara,
    dstItem := dstItem }

def sameArticle (a b : ArticleId) : Bool :=
  a.num == b.num && a.branch == b.branch

def hasArticle (arts : List ArticleId) (article : ArticleId) : Bool :=
  arts.any (fun entry => sameArticle entry article)

def lookupParaCount (counts : List ParaCount) (article : ArticleId) : Option Nat :=
  match counts.find? (fun entry => sameArticle entry.article article) with
  | some entry => some entry.count
  | none => none

def paraExists (counts : List ParaCount) (article : ArticleId) (para : Nat) : Bool :=
  (para == 0) ||
    (match lookupParaCount counts article with
      | some count => Nat.ble para count
      | none => false)

def itemExists (counts : List ItemCount) (article : ArticleId) (para item : Nat) : Bool :=
  (item == 0) ||
    counts.any (fun entry =>
      sameArticle entry.article article &&
      ((para == 0) || (entry.para == para)) &&
      Nat.ble item entry.count)

def refOkIn (arts : List ArticleId) (paras : List ParaCount) (items : List ItemCount) (r : Ref) : Bool :=
  hasArticle arts r.dst &&
  paraExists paras r.dst r.dstPara &&
  itemExists items r.dst r.dstPara r.dstItem

def articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 18 2, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 512 0, aid 513 0, aid 514 0, aid 515 0, aid 516 0, aid 517 0, aid 521 0, aid 522 0, aid 524 0, aid 525 0, aid 526 0, aid 527 0, aid 528 0, aid 529 0, aid 530 0, aid 531 0, aid 532 0, aid 533 0, aid 534 0, aid 535 0, aid 536 0, aid 537 0, aid 538 0, aid 539 0, aid 540 0, aid 541 0, aid 542 0, aid 543 0, aid 544 0, aid 545 0, aid 546 0, aid 547 0, aid 548 0, aid 549 0, aid 550 0, aid 551 0, aid 552 0, aid 553 0, aid 554 0, aid 555 0, aid 556 0, aid 557 0, aid 558 0, aid 559 0, aid 560 0, aid 561 0, aid 562 0, aid 563 0, aid 564 0, aid 565 0, aid 569 0, aid 570 0, aid 571 0, aid 572 0, aid 573 0, aid 574 0, aid 575 0, aid 576 0, aid 577 0, aid 578 0, aid 579 0, aid 580 0, aid 581 0, aid 582 0, aid 583 0, aid 584 0, aid 585 0, aid 586 0, aid 587 0, aid 588 0, aid 589 0, aid 590 0, aid 591 0, aid 592 0, aid 593 0, aid 594 0, aid 595 0, aid 596 0, aid 597 0, aid 598 0, aid 599 0, aid 600 0, aid 601 0, aid 602 0, aid 603 0, aid 604 0, aid 605 0, aid 606 0, aid 607 0, aid 608 0, aid 609 0, aid 610 0, aid 611 0, aid 612 0, aid 613 0, aid 614 0, aid 615 0, aid 616 0, aid 617 0, aid 618 0, aid 684 0, aid 685 0, aid 686 0, aid 687 0, aid 688 0, aid 689 0, aid 690 0, aid 691 0, aid 692 0, aid 693 0, aid 694 0, aid 695 0, aid 696 0, aid 697 0, aid 698 0, aid 699 0, aid 700 0, aid 701 0, aid 702 0, aid 703 0, aid 704 0, aid 705 0, aid 706 0, aid 707 0, aid 708 0, aid 709 0, aid 710 0, aid 711 0, aid 712 0, aid 713 0, aid 714 0, aid 715 0, aid 716 0, aid 737 0, aid 738 0, aid 739 0, aid 740 0, aid 741 0, aid 742 0, aid 743 0, aid 744 0, aid 745 0, aid 746 0, aid 747 0, aid 748 0, aid 749 0, aid 750 0, aid 751 0, aid 752 0, aid 753 0, aid 754 0, aid 755 0, aid 756 0, aid 757 0, aid 758 0, aid 759 0, aid 760 0, aid 761 0, aid 762 0, aid 763 0, aid 764 0, aid 765 0, aid 766 0, aid 767 0, aid 768 0, aid 769 0, aid 770 0, aid 771 0, aid 788 0, aid 789 0, aid 790 0, aid 791 0, aid 792 0, aid 793 0, aid 794 0, aid 795 0, aid 796 0, aid 797 0, aid 798 0, aid 799 0, aid 800 0, aid 801 0, aid 802 0, aid 803 0, aid 804 0, aid 805 0, aid 806 0, aid 807 0, aid 808 0, aid 809 0, aid 810 0, aid 811 0, aid 812 0, aid 813 0, aid 815 0, aid 816 0, aid 817 0, aid 818 0, aid 819 0, aid 820 0, aid 821 0, aid 822 0, aid 823 0, aid 824 0, aid 825 0, aid 826 0, aid 827 0, aid 828 0, aid 829 0, aid 830 0, aid 831 0, aid 842 0, aid 843 0, aid 844 0, aid 845 0, aid 846 0, aid 847 0, aid 848 0, aid 849 0, aid 850 0]

def paraCounts : List ParaCount := [pc 1 0 2, pc 2 0 1, pc 3 0 2, pc 4 0 2, pc 5 0 1, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 2, pc 10 0 1, pc 11 0 2, pc 12 0 2, pc 13 0 1, pc 14 0 1, pc 15 0 2, pc 16 0 3, pc 17 0 4, pc 18 0 2, pc 18 2 3, pc 19 0 4, pc 20 0 1, pc 21 0 3, pc 22 0 1, pc 23 0 2, pc 24 0 1, pc 25 0 2, pc 26 0 1, pc 27 0 1, pc 28 0 2, pc 29 0 1, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 501 0 1, pc 502 0 1, pc 503 0 2, pc 504 0 1, pc 505 0 1, pc 506 0 1, pc 507 0 1, pc 508 0 2, pc 509 0 2, pc 510 0 1, pc 511 0 2, pc 512 0 1, pc 513 0 2, pc 514 0 1, pc 515 0 1, pc 516 0 1, pc 517 0 1, pc 521 0 1, pc 522 0 1, pc 524 0 3, pc 525 0 1, pc 526 0 3, pc 527 0 4, pc 528 0 1, pc 529 0 1, pc 530 0 1, pc 531 0 1, pc 532 0 1, pc 533 0 2, pc 534 0 1, pc 535 0 1, pc 536 0 4, pc 537 0 1, pc 538 0 1, pc 539 0 3, pc 540 0 2, pc 541 0 1, pc 542 0 1, pc 543 0 1, pc 544 0 1, pc 545 0 1, pc 546 0 3, pc 547 0 2, pc 548 0 1, pc 549 0 1, pc 550 0 2, pc 551 0 1, pc 552 0 2, pc 553 0 1, pc 554 0 1, pc 555 0 2, pc 556 0 1, pc 557 0 1, pc 558 0 1, pc 559 0 2, pc 560 0 1, pc 561 0 2, pc 562 0 1, pc 563 0 2, pc 564 0 1, pc 565 0 1, pc 569 0 1, pc 570 0 1, pc 571 0 2, pc 572 0 1, pc 573 0 2, pc 574 0 1, pc 575 0 1, pc 576 0 3, pc 577 0 2, pc 578 0 2, pc 579 0 4, pc 580 0 1, pc 581 0 3, pc 582 0 5, pc 583 0 1, pc 584 0 3, pc 585 0 3, pc 586 0 1, pc 587 0 1, pc 588 0 2, pc 589 0 1, pc 590 0 1, pc 591 0 2, pc 592 0 6, pc 593 0 2, pc 594 0 1, pc 595 0 1, pc 596 0 3, pc 597 0 1, pc 598 0 2, pc 599 0 1, pc 600 0 1, pc 601 0 1, pc 602 0 1, pc 603 0 2, pc 604 0 1, pc 605 0 1, pc 606 0 1, pc 607 0 1, pc 608 0 1, pc 609 0 1, pc 610 0 1, pc 611 0 1, pc 612 0 1, pc 613 0 1, pc 614 0 1, pc 615 0 1, pc 616 0 2, pc 617 0 3, pc 618 0 1, pc 684 0 1, pc 685 0 2, pc 686 0 2, pc 687 0 1, pc 688 0 1, pc 689 0 1, pc 690 0 1, pc 691 0 1, pc 692 0 1, pc 693 0 1, pc 694 0 2, pc 695 0 1, pc 696 0 2, pc 697 0 4, pc 698 0 2, pc 699 0 2, pc 700 0 1, pc 701 0 1, pc 702 0 1, pc 703 0 2, pc 704 0 1, pc 705 0 1, pc 706 0 1, pc 707 0 1, pc 708 0 2, pc 709 0 1, pc 710 0 1, pc 711 0 2, pc 712 0 2, pc 713 0 1, pc 714 0 1, pc 715 0 4, pc 716 0 1, pc 737 0 2, pc 738 0 1, pc 739 0 2, pc 740 0 3, pc 741 0 2, pc 742 0 1, pc 743 0 2, pc 744 0 1, pc 745 0 1, pc 746 0 1, pc 747 0 1, pc 748 0 3, pc 749 0 2, pc 750 0 2, pc 751 0 1, pc 752 0 3, pc 753 0 3, pc 754 0 1, pc 755 0 1, pc 756 0 2, pc 757 0 3, pc 758 0 2, pc 759 0 3, pc 760 0 1, pc 761 0 1, pc 762 0 1, pc 763 0 1, pc 764 0 1, pc 765 0 2, pc 766 0 1, pc 767 0 3, pc 768 0 1, pc 769 0 2, pc 770 0 4, pc 771 0 1, pc 788 0 1, pc 789 0 1, pc 790 0 1, pc 791 0 1, pc 792 0 2, pc 793 0 1, pc 794 0 1, pc 795 0 1, pc 796 0 2, pc 797 0 5, pc 798 0 1, pc 799 0 3, pc 800 0 2, pc 801 0 1, pc 802 0 2, pc 803 0 4, pc 804 0 1, pc 805 0 5, pc 806 0 1, pc 807 0 1, pc 808 0 2, pc 809 0 3, pc 810 0 4, pc 811 0 1, pc 812 0 1, pc 813 0 1, pc 815 0 2, pc 816 0 1, pc 817 0 2, pc 818 0 1, pc 819 0 1, pc 820 0 1, pc 821 0 1, pc 822 0 3, pc 823 0 1, pc 824 0 1, pc 825 0 3, pc 826 0 1, pc 827 0 1, pc 828 0 1, pc 829 0 1, pc 830 0 1, pc 831 0 1, pc 842 0 1, pc 843 0 2, pc 844 0 1, pc 845 0 2, pc 846 0 1, pc 847 0 3, pc 848 0 2, pc 849 0 1, pc 850 0 1]

def itemCounts : List ItemCount := [ic 23 0 1 4, ic 28 0 1 2, ic 501 0 1 4, ic 502 0 1 13, ic 539 0 1 2, ic 541 0 1 3, ic 546 0 1 2, ic 569 0 1 4, ic 571 0 1 5, ic 577 0 2 2, ic 591 0 2 2, ic 601 0 1 7, ic 602 0 1 2, ic 694 0 1 2, ic 698 0 1 5, ic 708 0 1 2, ic 739 0 1 3, ic 741 0 1 2, ic 758 0 1 12, ic 770 0 2 2, ic 801 0 1 2, ic 809 0 1 4, ic 809 0 3 2, ic 810 0 1 4, ic 821 0 1 2, ic 823 0 1 3, ic 826 0 1 5, ic 827 0 1 2, ic 828 0 1 2, ic 842 0 1 5]

def refs : List Ref := [
  mkRef 6 0 1 4 0 0 0,
  mkRef 7 0 1 5 0 0 0,
  mkRef 7 0 1 11 0 2 0,
  mkRef 7 0 1 15 0 2 0,
  mkRef 7 0 1 17 0 2 0,
  mkRef 7 0 1 22 0 0 0,
  mkRef 29 0 1 526 0 2 0,
  mkRef 550 0 1 546 0 0 0,
  mkRef 556 0 1 524 0 0 0,
  mkRef 557 0 1 27 0 0 0,
  mkRef 557 0 1 31 0 0 0,
  mkRef 559 0 2 551 0 0 0,
  mkRef 564 0 1 572 0 0 0,
  mkRef 564 0 1 577 0 0 0,
  mkRef 564 0 1 579 0 0 0,
  mkRef 564 0 1 581 0 0 0,
  mkRef 564 0 1 585 0 0 0,
  mkRef 564 0 1 586 0 0 0,
  mkRef 564 0 1 587 0 0 0,
  mkRef 564 0 1 577 0 0 0,
  mkRef 564 0 1 585 0 0 0,
  mkRef 564 0 1 588 0 0 0,
  mkRef 564 0 1 579 0 2 0,
  mkRef 564 0 1 585 0 1 0,
  mkRef 569 0 1 684 0 0 0,
  mkRef 569 0 1 747 0 0 0,
  mkRef 587 0 1 576 0 0 0,
  mkRef 587 0 1 577 0 0 0,
  mkRef 587 0 1 584 0 0 0,
  mkRef 587 0 1 585 0 0 0,
  mkRef 593 0 2 576 0 1 0,
  mkRef 593 0 2 584 0 1 0,
  mkRef 593 0 2 585 0 1 0,
  mkRef 593 0 2 587 0 0 0,
  mkRef 593 0 2 576 0 1 0,
  mkRef 593 0 2 584 0 1 0,
  mkRef 593 0 2 585 0 1 0,
  mkRef 593 0 2 588 0 0 0,
  mkRef 593 0 2 576 0 1 0,
  mkRef 593 0 2 584 0 1 0,
  mkRef 593 0 2 585 0 1 0,
  mkRef 594 0 1 586 0 0 0,
  mkRef 611 0 1 616 0 1 0,
  mkRef 615 0 1 524 0 1 0,
  mkRef 684 0 1 747 0 0 0,
  mkRef 697 0 4 9 0 0 0,
  mkRef 707 0 1 572 0 0 0,
  mkRef 707 0 1 739 0 1 0,
  mkRef 707 0 1 740 0 1 0,
  mkRef 707 0 1 703 0 2 0,
  mkRef 707 0 1 739 0 1 0,
  mkRef 712 0 2 576 0 1 0,
  mkRef 746 0 1 712 0 1 0,
  mkRef 754 0 1 745 0 0 0,
  mkRef 755 0 1 743 0 0 0,
  mkRef 755 0 1 745 0 0 0,
  mkRef 755 0 1 753 0 3 0,
  mkRef 755 0 1 743 0 1 0,
  mkRef 755 0 1 745 0 0 0,
  mkRef 756 0 1 738 0 0 0,
  mkRef 756 0 1 739 0 0 0,
  mkRef 756 0 1 740 0 0 0,
  mkRef 756 0 1 741 0 0 0,
  mkRef 756 0 1 742 0 0 0,
  mkRef 756 0 1 739 0 2 0,
  mkRef 756 0 1 744 0 0 0,
  mkRef 756 0 1 746 0 0 0,
  mkRef 756 0 1 747 0 0 0,
  mkRef 756 0 1 741 0 1 0,
  mkRef 756 0 1 744 0 0 0,
  mkRef 756 0 1 753 0 1 0,
  mkRef 756 0 1 755 0 0 0,
  mkRef 756 0 1 747 0 0 0,
  mkRef 756 0 2 739 0 1 0,
  mkRef 767 0 1 765 0 1 0,
  mkRef 768 0 1 580 0 0 0,
  mkRef 768 0 1 581 0 0 0,
  mkRef 768 0 1 582 0 2 0,
  mkRef 768 0 1 587 0 0 0,
  mkRef 769 0 2 757 0 2 0,
  mkRef 769 0 2 758 0 0 0,
  mkRef 769 0 2 758 0 1 0,
  mkRef 770 0 2 758 0 1 0,
  mkRef 796 0 1 793 0 0 0,
  mkRef 796 0 2 792 0 1 0,
  mkRef 797 0 3 793 0 0 0,
  mkRef 800 0 1 798 0 0 0,
  mkRef 800 0 2 797 0 4 0,
  mkRef 802 0 2 843 0 2 0,
  mkRef 802 0 2 844 0 0 0,
  mkRef 802 0 2 846 0 0 0,
  mkRef 805 0 3 793 0 0 0,
  mkRef 809 0 3 577 0 2 1,
  mkRef 826 0 1 739 0 1 0,
  mkRef 826 0 1 707 0 0 0,
  mkRef 826 0 1 756 0 1 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 96 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 264 := by native_decide

def relativeRefs : List Ref := [
  mkRef 5 0 1 4 0 0 0,
  mkRef 7 0 1 6 0 0 0,
  mkRef 12 0 2 12 0 1 0,
  mkRef 13 0 1 12 0 1 0,
  mkRef 15 0 2 15 0 1 0,
  mkRef 17 0 2 17 0 1 0,
  mkRef 18 0 2 18 0 1 0,
  mkRef 18 0 2 18 0 1 0,
  mkRef 18 2 2 18 2 1 0,
  mkRef 18 2 2 18 2 1 0,
  mkRef 23 0 2 23 0 1 0,
  mkRef 23 0 2 23 0 1 2,
  mkRef 25 0 2 25 0 1 0,
  mkRef 28 0 2 28 0 1 0,
  mkRef 28 0 2 28 0 1 1,
  mkRef 30 0 2 30 0 1 0,
  mkRef 508 0 2 508 0 1 0,
  mkRef 509 0 2 509 0 1 0,
  mkRef 509 0 2 509 0 1 0,
  mkRef 524 0 2 524 0 1 0,
  mkRef 526 0 2 526 0 1 0,
  mkRef 526 0 2 526 0 1 0,
  mkRef 526 0 3 526 0 2 0,
  mkRef 527 0 1 526 0 1 0,
  mkRef 527 0 2 527 0 1 0,
  mkRef 527 0 2 527 0 1 0,
  mkRef 528 0 1 527 0 0 0,
  mkRef 533 0 2 533 0 1 0,
  mkRef 539 0 3 539 0 2 0,
  mkRef 541 0 1 540 0 0 0,
  mkRef 546 0 2 546 0 1 0,
  mkRef 547 0 1 546 0 1 0,
  mkRef 547 0 2 547 0 1 0,
  mkRef 548 0 1 547 0 2 0,
  mkRef 555 0 2 555 0 1 0,
  mkRef 571 0 2 571 0 1 0,
  mkRef 576 0 2 576 0 1 0,
  mkRef 577 0 2 577 0 1 0,
  mkRef 578 0 2 578 0 1 0,
  mkRef 579 0 2 579 0 1 0,
  mkRef 581 0 2 581 0 1 0,
  mkRef 582 0 2 582 0 1 0,
  mkRef 582 0 3 582 0 2 0,
  mkRef 583 0 1 582 0 0 0,
  mkRef 583 0 1 582 0 2 0,
  mkRef 583 0 1 582 0 5 0,
  mkRef 584 0 2 584 0 1 0,
  mkRef 584 0 3 584 0 1 0,
  mkRef 584 0 3 584 0 1 0,
  mkRef 585 0 2 585 0 1 0,
  mkRef 585 0 3 585 0 1 0,
  mkRef 588 0 1 587 0 0 0,
  mkRef 588 0 2 588 0 1 0,
  mkRef 591 0 2 591 0 1 0,
  mkRef 592 0 2 592 0 1 0,
  mkRef 592 0 4 592 0 3 0,
  mkRef 593 0 2 593 0 1 0,
  mkRef 598 0 2 598 0 1 0,
  mkRef 598 0 2 598 0 1 0,
  mkRef 602 0 1 601 0 0 1,
  mkRef 603 0 2 603 0 1 0,
  mkRef 616 0 2 616 0 1 0,
  mkRef 617 0 2 617 0 1 0,
  mkRef 686 0 2 686 0 1 0,
  mkRef 694 0 2 694 0 1 0,
  mkRef 694 0 2 694 0 1 0,
  mkRef 697 0 4 697 0 3 0,
  mkRef 703 0 1 702 0 0 0,
  mkRef 703 0 2 703 0 1 0,
  mkRef 711 0 2 711 0 1 0,
  mkRef 712 0 2 712 0 1 0,
  mkRef 712 0 2 576 0 1 0,
  mkRef 715 0 2 715 0 1 0,
  mkRef 715 0 4 715 0 3 0,
  mkRef 739 0 2 739 0 1 0,
  mkRef 740 0 2 740 0 1 0,
  mkRef 743 0 2 743 0 1 0,
  mkRef 744 0 1 743 0 0 0,
  mkRef 748 0 2 748 0 1 0,
  mkRef 749 0 2 749 0 1 0,
  mkRef 750 0 2 750 0 1 0,
  mkRef 751 0 1 750 0 2 0,
  mkRef 752 0 2 752 0 1 0,
  mkRef 753 0 2 753 0 1 0,
  mkRef 756 0 1 743 0 0 0,
  mkRef 756 0 1 743 0 0 0,
  mkRef 756 0 2 756 0 1 0,
  mkRef 758 0 2 758 0 1 7,
  mkRef 759 0 1 758 0 1 1,
  mkRef 759 0 2 759 0 1 0,
  mkRef 759 0 2 759 0 1 0,
  mkRef 767 0 2 767 0 1 0,
  mkRef 769 0 2 768 0 0 0,
  mkRef 770 0 2 758 0 1 7,
  mkRef 788 0 1 789 0 0 0,
  mkRef 794 0 1 793 0 0 0,
  mkRef 796 0 2 796 0 1 0,
  mkRef 797 0 2 797 0 1 0,
  mkRef 797 0 4 796 0 0 0,
  mkRef 798 0 1 797 0 4 0,
  mkRef 799 0 1 798 0 0 0,
  mkRef 799 0 2 799 0 1 0,
  mkRef 799 0 2 798 0 0 0,
  mkRef 800 0 2 800 0 1 0,
  mkRef 802 0 2 802 0 1 0,
  mkRef 805 0 2 805 0 1 0,
  mkRef 805 0 3 805 0 2 0,
  mkRef 808 0 2 808 0 1 0,
  mkRef 808 0 2 808 0 1 0,
  mkRef 810 0 2 810 0 1 1,
  mkRef 810 0 3 810 0 1 0,
  mkRef 810 0 3 810 0 2 0,
  mkRef 811 0 1 810 0 0 0,
  mkRef 811 0 1 810 0 1 2,
  mkRef 817 0 2 817 0 1 0,
  mkRef 825 0 2 825 0 1 0,
  mkRef 825 0 3 825 0 2 0,
  mkRef 843 0 1 842 0 0 0,
  mkRef 843 0 1 842 0 0 0,
  mkRef 843 0 1 842 0 0 2,
  mkRef 843 0 2 842 0 0 2,
  mkRef 845 0 2 845 0 1 0,
  mkRef 845 0 2 845 0 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 123 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 地方自治法 (昭和二十二年法律第六十七号)
def law_322ac0000000067Articles : List ArticleId := [aid 1 0, aid 1 2, aid 1 3, aid 2 0, aid 3 0, aid 4 0, aid 4 2, aid 5 0, aid 6 0, aid 6 2, aid 7 0, aid 7 2, aid 8 0, aid 8 2, aid 9 0, aid 9 2, aid 9 3, aid 9 4, aid 9 5, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 13 2, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 74 0, aid 74 2, aid 74 3, aid 74 4, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 92 2, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 100 2, aid 101 0, aid 102 0, aid 102 2, aid 103 0, aid 104 0, aid 105 0, aid 105 2, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 115 2, aid 115 3, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 138 2, aid 138 3, aid 138 4, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 154 2, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 180 2, aid 180 3, aid 180 4, aid 180 5, aid 180 6, aid 180 7, aid 180 8, aid 180 9, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 184 2, aid 185 0, aid 185 2, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 197 2, aid 198 0, aid 198 2, aid 198 3, aid 198 4, aid 199 0, aid 199 2, aid 199 3, aid 200 0, aid 200 2, aid 201 0, aid 202 0, aid 202 2, aid 202 3, aid 202 4, aid 202 5, aid 202 6, aid 202 7, aid 202 8, aid 202 9, aid 203 0, aid 203 2, aid 204 0, aid 204 2, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 231 2, aid 231 3, aid 231 4, aid 232 0, aid 232 2, aid 232 3, aid 232 4, aid 232 5, aid 232 6, aid 233 0, aid 233 2, aid 234 0, aid 234 2, aid 234 3, aid 235 0, aid 235 2, aid 235 3, aid 235 4, aid 235 5, aid 236 0, aid 237 0, aid 238 0, aid 238 2, aid 238 3, aid 238 4, aid 238 5, aid 238 6, aid 238 7, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 242 2, aid 242 3, aid 243 0, aid 243 2, aid 243 3, aid 243 4, aid 243 5, aid 244 0, aid 244 2, aid 244 3, aid 244 4, aid 244 5, aid 244 6, aid 245 0, aid 245 2, aid 245 3, aid 245 4, aid 245 5, aid 245 6, aid 245 7, aid 245 8, aid 245 9, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 250 2, aid 250 3, aid 250 4, aid 250 5, aid 250 6, aid 250 7, aid 250 8, aid 250 9, aid 250 10, aid 250 11, aid 250 12, aid 250 13, aid 250 14, aid 250 15, aid 250 16, aid 250 17, aid 250 18, aid 250 19, aid 250 20, aid 251 0, aid 251 2, aid 251 3, aid 251 4, aid 251 5, aid 251 6, aid 251 7, aid 252 0, aid 252 2, aid 252 3, aid 252 4, aid 252 5, aid 252 6, aid 252 7, aid 252 8, aid 252 9, aid 252 10, aid 252 11, aid 252 12, aid 252 13, aid 252 14, aid 252 15, aid 252 16, aid 252 17, aid 252 18, aid 252 19, aid 252 20, aid 252 21, aid 252 22, aid 252 23, aid 252 24, aid 252 25, aid 252 26, aid 252 27, aid 252 28, aid 252 29, aid 252 30, aid 252 31, aid 252 32, aid 252 33, aid 252 34, aid 252 35, aid 252 36, aid 252 37, aid 252 38, aid 252 39, aid 252 40, aid 252 41, aid 252 42, aid 252 43, aid 252 44, aid 252 45, aid 252 46, aid 253 0, aid 254 0, aid 255 0, aid 255 2, aid 255 3, aid 255 4, aid 255 5, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 260 2, aid 260 3, aid 260 4, aid 260 5, aid 260 6, aid 260 7, aid 260 8, aid 260 9, aid 260 10, aid 260 11, aid 260 12, aid 260 13, aid 260 14, aid 260 15, aid 260 16, aid 260 17, aid 260 18, aid 260 19, aid 260 20, aid 260 21, aid 260 22, aid 260 23, aid 260 24, aid 260 25, aid 260 26, aid 260 27, aid 260 28, aid 260 29, aid 260 30, aid 260 31, aid 260 32, aid 260 33, aid 260 34, aid 260 35, aid 260 36, aid 260 37, aid 260 38, aid 260 39, aid 260 40, aid 260 41, aid 260 42, aid 260 43, aid 260 44, aid 260 45, aid 260 46, aid 260 47, aid 260 48, aid 260 49, aid 261 0, aid 262 0, aid 263 0, aid 263 2, aid 263 3, aid 264 0, aid 281 0, aid 281 2, aid 281 3, aid 281 4, aid 281 5, aid 281 6, aid 282 0, aid 282 2, aid 283 0, aid 284 0, aid 285 0, aid 285 2, aid 286 0, aid 286 2, aid 287 0, aid 287 2, aid 287 3, aid 287 4, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 291 2, aid 291 3, aid 291 4, aid 291 5, aid 291 6, aid 291 7, aid 291 8, aid 291 9, aid 291 10, aid 291 11, aid 291 12, aid 291 13, aid 292 0, aid 293 0, aid 293 2, aid 294 0, aid 295 0, aid 296 0, aid 296 2, aid 296 3, aid 296 4, aid 296 5, aid 296 6, aid 297 0, aid 298 0, aid 299 0]

def law_322ac0000000067ParaCounts : List ParaCount := [pc 1 0 1, pc 1 2 2, pc 1 3 3, pc 2 0 17, pc 3 0 7, pc 4 0 3, pc 4 2 4, pc 5 0 2, pc 6 0 4, pc 6 2 5, pc 7 0 8, pc 7 2 3, pc 8 0 3, pc 8 2 6, pc 9 0 11, pc 9 2 6, pc 9 3 6, pc 9 4 1, pc 9 5 2, pc 10 0 2, pc 11 0 1, pc 12 0 2, pc 13 0 3, pc 13 2 1, pc 14 0 3, pc 15 0 2, pc 16 0 5, pc 17 0 1, pc 18 0 1, pc 19 0 3, pc 20 0 1, pc 74 0 9, pc 74 2 13, pc 74 3 4, pc 74 4 6, pc 75 0 6, pc 76 0 4, pc 77 0 1, pc 78 0 1, pc 79 0 1, pc 80 0 4, pc 81 0 2, pc 82 0 2, pc 83 0 1, pc 84 0 1, pc 85 0 2, pc 86 0 4, pc 87 0 2, pc 88 0 2, pc 89 0 3, pc 90 0 7, pc 91 0 8, pc 92 0 2, pc 92 2 1, pc 93 0 2, pc 94 0 1, pc 95 0 1, pc 96 0 2, pc 97 0 2, pc 98 0 2, pc 99 0 1, pc 100 0 20, pc 100 2 1, pc 101 0 8, pc 102 0 7, pc 102 2 8, pc 103 0 2, pc 104 0 1, pc 105 0 1, pc 105 2 1, pc 106 0 3, pc 107 0 1, pc 108 0 1, pc 109 0 9, pc 110 0 1, pc 112 0 3, pc 113 0 1, pc 114 0 2, pc 115 0 2, pc 115 2 2, pc 115 3 1, pc 116 0 2, pc 117 0 1, pc 118 0 6, pc 119 0 1, pc 120 0 1, pc 121 0 2, pc 122 0 1, pc 123 0 4, pc 124 0 1, pc 125 0 1, pc 126 0 1, pc 127 0 3, pc 128 0 1, pc 129 0 2, pc 130 0 3, pc 131 0 1, pc 132 0 1, pc 133 0 1, pc 134 0 2, pc 135 0 3, pc 136 0 1, pc 137 0 1, pc 138 0 8, pc 138 2 4, pc 138 3 3, pc 138 4 3, pc 139 0 2, pc 140 0 2, pc 141 0 2, pc 142 0 1, pc 143 0 4, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 1, pc 148 0 1, pc 149 0 1, pc 150 0 9, pc 151 0 1, pc 152 0 3, pc 153 0 2, pc 154 0 1, pc 154 2 1, pc 155 0 3, pc 156 0 5, pc 157 0 4, pc 158 0 2, pc 159 0 2, pc 160 0 1, pc 161 0 2, pc 162 0 1, pc 163 0 1, pc 164 0 2, pc 165 0 2, pc 166 0 3, pc 167 0 3, pc 168 0 2, pc 169 0 2, pc 170 0 3, pc 171 0 5, pc 172 0 4, pc 173 0 1, pc 174 0 4, pc 175 0 2, pc 176 0 8, pc 177 0 3, pc 178 0 3, pc 179 0 4, pc 180 0 2, pc 180 2 1, pc 180 3 1, pc 180 4 2, pc 180 5 8, pc 180 6 1, pc 180 7 1, pc 180 8 1, pc 180 9 2, pc 181 0 2, pc 182 0 8, pc 183 0 4, pc 184 0 2, pc 184 2 2, pc 185 0 2, pc 185 2 1, pc 186 0 1, pc 187 0 3, pc 188 0 1, pc 189 0 3, pc 190 0 1, pc 191 0 3, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 2, pc 196 0 6, pc 197 0 1, pc 197 2 2, pc 198 0 1, pc 198 2 2, pc 198 3 2, pc 198 4 5, pc 199 0 15, pc 199 2 1, pc 199 3 4, pc 200 0 7, pc 200 2 4, pc 201 0 1, pc 202 0 1, pc 202 2 5, pc 202 3 3, pc 202 4 4, pc 202 5 5, pc 202 6 5, pc 202 7 3, pc 202 8 1, pc 202 9 1, pc 203 0 4, pc 203 2 5, pc 204 0 3, pc 204 2 1, pc 205 0 1, pc 206 0 4, pc 207 0 1, pc 208 0 2, pc 209 0 2, pc 210 0 1, pc 211 0 2, pc 212 0 2, pc 213 0 2, pc 214 0 1, pc 215 0 1, pc 216 0 1, pc 217 0 2, pc 218 0 4, pc 219 0 2, pc 220 0 3, pc 221 0 3, pc 222 0 2, pc 223 0 1, pc 224 0 1, pc 225 0 1, pc 226 0 1, pc 227 0 1, pc 228 0 3, pc 229 0 5, pc 230 0 2, pc 231 0 1, pc 231 2 5, pc 231 3 12, pc 231 4 9, pc 232 0 2, pc 232 2 1, pc 232 3 1, pc 232 4 2, pc 232 5 2, pc 232 6 2, pc 233 0 7, pc 233 2 1, pc 234 0 6, pc 234 2 2, pc 234 3 1, pc 235 0 2, pc 235 2 3, pc 235 3 3, pc 235 4 3, pc 235 5 1, pc 236 0 4, pc 237 0 3, pc 238 0 4, pc 238 2 3, pc 238 3 2, pc 238 4 9, pc 238 5 9, pc 238 6 2, pc 238 7 4, pc 239 0 5, pc 240 0 4, pc 241 0 8, pc 242 0 11, pc 242 2 12, pc 242 3 5, pc 243 0 1, pc 243 2 10, pc 243 3 3, pc 243 4 1, pc 243 5 1, pc 244 0 3, pc 244 2 11, pc 244 3 3, pc 244 4 4, pc 244 5 2, pc 244 6 4, pc 245 0 1, pc 245 2 1, pc 245 3 6, pc 245 4 3, pc 245 5 5, pc 245 6 1, pc 245 7 4, pc 245 8 15, pc 245 9 5, pc 246 0 1, pc 247 0 3, pc 248 0 1, pc 249 0 2, pc 250 0 2, pc 250 2 3, pc 250 3 2, pc 250 4 1, pc 250 5 1, pc 250 6 2, pc 250 7 2, pc 250 8 2, pc 250 9 17, pc 250 10 3, pc 250 11 4, pc 250 12 1, pc 250 13 7, pc 250 14 5, pc 250 15 2, pc 250 16 2, pc 250 17 2, pc 250 18 2, pc 250 19 2, pc 250 20 1, pc 251 0 6, pc 251 2 10, pc 251 3 15, pc 251 4 1, pc 251 5 10, pc 251 6 6, pc 251 7 5, pc 252 0 8, pc 252 2 7, pc 252 3 3, pc 252 4 2, pc 252 5 1, pc 252 6 1, pc 252 7 3, pc 252 8 1, pc 252 9 5, pc 252 10 1, pc 252 11 5, pc 252 12 1, pc 252 13 1, pc 252 14 3, pc 252 15 1, pc 252 16 1, pc 252 17 4, pc 252 18 4, pc 252 19 2, pc 252 20 11, pc 252 21 1, pc 252 22 2, pc 252 23 1, pc 252 24 3, pc 252 25 1, pc 252 26 1, pc 252 27 3, pc 252 28 3, pc 252 29 1, pc 252 30 2, pc 252 31 5, pc 252 32 10, pc 252 33 2, pc 252 34 2, pc 252 35 6, pc 252 36 8, pc 252 37 5, pc 252 38 6, pc 252 39 15, pc 252 40 6, pc 252 41 6, pc 252 42 6, pc 252 43 9, pc 252 44 1, pc 252 45 1, pc 252 46 1, pc 253 0 2, pc 254 0 1, pc 255 0 1, pc 255 2 2, pc 255 3 1, pc 255 4 1, pc 255 5 4, pc 256 0 1, pc 257 0 2, pc 258 0 2, pc 259 0 5, pc 260 0 3, pc 260 2 17, pc 260 3 2, pc 260 4 2, pc 260 5 1, pc 260 6 1, pc 260 7 1, pc 260 8 1, pc 260 9 1, pc 260 10 1, pc 260 11 1, pc 260 12 1, pc 260 13 1, pc 260 14 2, pc 260 15 1, pc 260 16 1, pc 260 17 1, pc 260 18 4, pc 260 19 1, pc 260 20 1, pc 260 21 1, pc 260 22 2, pc 260 23 1, pc 260 24 1, pc 260 25 1, pc 260 26 1, pc 260 27 2, pc 260 28 4, pc 260 29 1, pc 260 30 4, pc 260 31 3, pc 260 32 2, pc 260 33 1, pc 260 34 1, pc 260 35 1, pc 260 36 1, pc 260 37 2, pc 260 38 1, pc 260 39 4, pc 260 40 2, pc 260 41 3, pc 260 42 1, pc 260 43 1, pc 260 44 5, pc 260 45 4, pc 260 46 5, pc 260 47 2, pc 260 48 1, pc 260 49 12, pc 261 0 5, pc 262 0 2, pc 263 0 1, pc 263 2 3, pc 263 3 5, pc 264 0 1, pc 281 0 2, pc 281 2 3, pc 281 3 1, pc 281 4 12, pc 281 5 1, pc 281 6 1, pc 282 0 4, pc 282 2 3, pc 283 0 3, pc 284 0 4, pc 285 0 1, pc 285 2 3, pc 286 0 2, pc 286 2 4, pc 287 0 2, pc 287 2 11, pc 287 3 3, pc 287 4 1, pc 288 0 1, pc 289 0 1, pc 290 0 1, pc 291 0 3, pc 291 2 5, pc 291 3 8, pc 291 4 4, pc 291 5 2, pc 291 6 8, pc 291 7 6, pc 291 8 3, pc 291 9 2, pc 291 10 4, pc 291 11 1, pc 291 12 4, pc 291 13 1, pc 292 0 1, pc 293 0 1, pc 293 2 1, pc 294 0 3, pc 295 0 4, pc 296 0 3, pc 296 2 4, pc 296 3 3, pc 296 4 2, pc 296 5 3, pc 296 6 3, pc 297 0 1, pc 298 0 3, pc 299 0 1]

def law_322ac0000000067ItemCounts : List ItemCount := [ic 2 0 9 2, ic 4 2 2 3, ic 8 0 1 4, ic 74 0 6 3, ic 74 3 1 2, ic 74 4 1 3, ic 74 4 5 2, ic 96 0 1 15, ic 109 0 3 3, ic 135 0 1 4, ic 149 0 1 9, ic 150 0 1 2, ic 150 0 2 2, ic 170 0 2 7, ic 177 0 1 2, ic 180 5 1 4, ic 180 5 2 5, ic 180 5 3 2, ic 180 6 1 4, ic 202 7 1 3, ic 215 0 1 7, ic 238 0 1 8, ic 238 0 2 6, ic 238 4 2 6, ic 239 0 1 3, ic 240 0 4 8, ic 242 2 1 4, ic 242 2 2 4, ic 245 0 1 3, ic 245 5 2 3, ic 245 6 1 3, ic 245 7 2 3, ic 245 9 2 3, ic 247 0 2 2, ic 250 9 9 2, ic 250 13 1 4, ic 250 16 1 4, ic 251 0 4 9, ic 251 3 1 2, ic 251 3 4 3, ic 251 3 15 7, ic 251 5 1 4, ic 251 5 2 4, ic 251 6 1 4, ic 251 6 2 4, ic 251 7 1 2, ic 251 7 2 3, ic 252 0 1 2, ic 252 0 3 2, ic 252 0 5 3, ic 252 4 1 5, ic 252 4 2 5, ic 252 8 1 5, ic 252 9 1 2, ic 252 9 2 2, ic 252 9 3 2, ic 252 15 1 4, ic 252 19 1 20, ic 252 27 3 5, ic 252 28 1 3, ic 252 28 3 12, ic 252 36 1 2, ic 252 36 5 3, ic 252 39 8 4, ic 255 2 1 4, ic 260 2 2 4, ic 260 2 3 8, ic 260 12 1 4, ic 260 20 1 6, ic 260 27 1 3, ic 260 34 1 3, ic 260 45 1 2, ic 260 46 1 4, ic 260 48 1 4, ic 260 49 2 4, ic 287 0 1 7, ic 291 4 1 9]

def law_322ac0000000067Refs : List Ref := [
  mkRef 16 0 1 252 19 1 0,
]

def law_322ac0000000067DanglingRefs : List Ref := [
]

def law_322ac0000000067RefsOk : Bool := law_322ac0000000067Refs.all (refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts)

theorem law_322ac0000000067_refs_ok : law_322ac0000000067RefsOk = true := by native_decide
theorem law_322ac0000000067_dangling_refs_not_ok : law_322ac0000000067DanglingRefs.all (fun r => !(refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts r)) = true := by native_decide
theorem law_322ac0000000067_refs_count : law_322ac0000000067Refs.length = 1 := by native_decide

-- 外部参照: 航空法 (昭和二十七年法律第二百三十一号)
def law_327ac0000000231Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 3 3, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 7 2, aid 8 0, aid 8 2, aid 8 3, aid 8 4, aid 8 5, aid 9 0, aid 10 0, aid 10 2, aid 11 0, aid 12 0, aid 13 0, aid 13 2, aid 13 3, aid 13 4, aid 13 5, aid 14 0, aid 14 2, aid 14 3, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 19 2, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 29 2, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 35 2, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 47 2, aid 47 3, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 51 2, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 55 2, aid 56 0, aid 56 2, aid 56 3, aid 56 4, aid 56 5, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 71 2, aid 71 3, aid 71 4, aid 71 5, aid 71 6, aid 72 0, aid 73 0, aid 73 2, aid 73 3, aid 73 4, aid 74 0, aid 75 0, aid 76 0, aid 76 2, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 81 2, aid 82 0, aid 82 2, aid 83 0, aid 83 2, aid 84 0, aid 85 0, aid 86 0, aid 86 2, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 94 2, aid 95 0, aid 95 2, aid 95 3, aid 96 0, aid 96 2, aid 97 0, aid 98 0, aid 99 0, aid 99 2, aid 99 3, aid 99 4, aid 99 5, aid 99 6, aid 99 7, aid 99 8, aid 99 9, aid 99 10, aid 99 11, aid 99 12, aid 99 13, aid 99 14, aid 99 15, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 103 2, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 107 2, aid 107 3, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 111 2, aid 111 3, aid 111 4, aid 111 5, aid 111 6, aid 111 7, aid 111 8, aid 111 9, aid 111 10, aid 112 0, aid 113 0, aid 113 2, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 120 2, aid 121 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 129 2, aid 129 3, aid 129 4, aid 129 5, aid 130 0, aid 130 2, aid 131 0, aid 131 2, aid 132 0, aid 132 2, aid 132 3, aid 132 4, aid 132 5, aid 132 6, aid 132 7, aid 132 8, aid 132 9, aid 132 10, aid 132 11, aid 132 12, aid 132 13, aid 132 14, aid 132 15, aid 132 16, aid 132 17, aid 132 18, aid 132 19, aid 132 20, aid 132 21, aid 132 22, aid 132 23, aid 132 24, aid 132 25, aid 132 26, aid 132 27, aid 132 28, aid 132 29, aid 132 30, aid 132 31, aid 132 32, aid 132 33, aid 132 34, aid 132 35, aid 132 36, aid 132 37, aid 132 38, aid 132 39, aid 132 40, aid 132 41, aid 132 42, aid 132 43, aid 132 44, aid 132 45, aid 132 46, aid 132 47, aid 132 48, aid 132 49, aid 132 50, aid 132 51, aid 132 52, aid 132 53, aid 132 54, aid 132 55, aid 132 56, aid 132 57, aid 132 58, aid 132 59, aid 132 60, aid 132 61, aid 132 62, aid 132 63, aid 132 64, aid 132 65, aid 132 66, aid 132 67, aid 132 68, aid 132 69, aid 132 70, aid 132 71, aid 132 72, aid 132 73, aid 132 74, aid 132 75, aid 132 76, aid 132 77, aid 132 78, aid 132 79, aid 132 80, aid 132 81, aid 132 82, aid 132 83, aid 132 84, aid 132 85, aid 132 86, aid 132 87, aid 132 88, aid 132 89, aid 132 90, aid 132 91, aid 132 92, aid 133 0, aid 134 0, aid 134 2, aid 134 3, aid 134 4, aid 135 0, aid 135 2, aid 136 0, aid 137 0, aid 137 2, aid 137 3, aid 137 4, aid 138 0, aid 143 0, aid 143 2, aid 144 0, aid 145 0, aid 145 2, aid 145 3, aid 146 0, aid 147 0, aid 148 0, aid 148 2, aid 148 3, aid 149 0, aid 149 2, aid 149 3, aid 150 0, aid 150 2, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 154 2, aid 154 3, aid 155 0, aid 156 0, aid 157 0, aid 157 2, aid 157 3, aid 157 4, aid 157 5, aid 157 6, aid 157 7, aid 157 8, aid 157 9, aid 157 10, aid 157 11, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0]

def law_327ac0000000231ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 22, pc 3 0 1, pc 3 2 1, pc 3 3 1, pc 4 0 2, pc 5 0 1, pc 6 0 1, pc 7 0 1, pc 7 2 1, pc 8 0 3, pc 8 2 1, pc 8 3 3, pc 8 4 3, pc 8 5 2, pc 9 0 2, pc 10 0 7, pc 10 2 2, pc 11 0 3, pc 12 0 4, pc 13 0 5, pc 13 2 5, pc 13 3 1, pc 13 4 1, pc 13 5 2, pc 14 0 1, pc 14 2 7, pc 14 3 2, pc 15 0 1, pc 16 0 2, pc 17 0 4, pc 18 0 5, pc 19 0 3, pc 19 2 1, pc 20 0 6, pc 21 0 1, pc 22 0 1, pc 23 0 1, pc 24 0 1, pc 25 0 3, pc 26 0 2, pc 27 0 2, pc 28 0 3, pc 29 0 6, pc 29 2 2, pc 30 0 1, pc 31 0 3, pc 32 0 1, pc 33 0 3, pc 34 0 3, pc 35 0 5, pc 35 2 2, pc 36 0 1, pc 37 0 2, pc 38 0 4, pc 39 0 2, pc 40 0 1, pc 41 0 3, pc 42 0 4, pc 43 0 2, pc 44 0 5, pc 45 0 2, pc 46 0 1, pc 47 0 3, pc 47 2 3, pc 47 3 2, pc 48 0 1, pc 49 0 8, pc 50 0 3, pc 51 0 6, pc 51 2 3, pc 52 0 3, pc 53 0 3, pc 54 0 2, pc 55 0 4, pc 55 2 5, pc 56 0 4, pc 56 2 2, pc 56 3 3, pc 56 4 7, pc 56 5 1, pc 57 0 1, pc 58 0 3, pc 59 0 1, pc 60 0 1, pc 61 0 2, pc 62 0 1, pc 63 0 1, pc 64 0 1, pc 65 0 2, pc 66 0 2, pc 67 0 2, pc 68 0 1, pc 69 0 1, pc 70 0 1, pc 71 0 1, pc 71 2 1, pc 71 3 4, pc 71 4 3, pc 71 5 3, pc 71 6 1, pc 72 0 11, pc 73 0 1, pc 73 2 1, pc 73 3 1, pc 73 4 5, pc 74 0 1, pc 75 0 1, pc 76 0 3, pc 76 2 1, pc 77 0 1, pc 78 0 5, pc 79 0 1, pc 80 0 1, pc 81 0 1, pc 81 2 1, pc 82 0 3, pc 82 2 1, pc 83 0 1, pc 83 2 1, pc 84 0 2, pc 85 0 1, pc 86 0 2, pc 86 2 2, pc 87 0 2, pc 88 0 1, pc 89 0 1, pc 90 0 1, pc 91 0 2, pc 92 0 2, pc 93 0 1, pc 94 0 1, pc 94 2 2, pc 95 0 1, pc 95 2 4, pc 95 3 1, pc 96 0 6, pc 96 2 3, pc 97 0 4, pc 98 0 1, pc 99 0 2, pc 99 2 1, pc 99 3 3, pc 99 4 1, pc 99 5 2, pc 99 6 3, pc 99 7 2, pc 99 8 1, pc 99 9 2, pc 99 10 1, pc 99 11 1, pc 99 12 1, pc 99 13 1, pc 99 14 2, pc 99 15 1, pc 100 0 4, pc 101 0 2, pc 102 0 2, pc 103 0 1, pc 103 2 7, pc 104 0 4, pc 105 0 4, pc 106 0 2, pc 107 0 1, pc 107 2 4, pc 107 3 11, pc 108 0 2, pc 109 0 4, pc 110 0 1, pc 111 0 2, pc 111 2 1, pc 111 3 4, pc 111 4 1, pc 111 5 1, pc 111 6 1, pc 111 7 6, pc 111 8 3, pc 111 9 2, pc 111 10 1, pc 112 0 1, pc 113 0 2, pc 113 2 3, pc 114 0 2, pc 115 0 2, pc 116 0 3, pc 117 0 1, pc 118 0 1, pc 119 0 1, pc 120 0 1, pc 120 2 3, pc 121 0 1, pc 123 0 2, pc 124 0 1, pc 125 0 2, pc 126 0 5, pc 127 0 1, pc 128 0 1, pc 129 0 3, pc 129 2 1, pc 129 3 3, pc 129 4 1, pc 129 5 1, pc 130 0 1, pc 130 2 1, pc 131 0 1, pc 131 2 1, pc 132 0 1, pc 132 2 1, pc 132 3 1, pc 132 4 3, pc 132 5 2, pc 132 6 2, pc 132 7 1, pc 132 8 2, pc 132 9 1, pc 132 10 1, pc 132 11 2, pc 132 12 1, pc 132 13 10, pc 132 14 2, pc 132 15 2, pc 132 16 6, pc 132 17 3, pc 132 18 2, pc 132 19 2, pc 132 20 1, pc 132 21 1, pc 132 22 2, pc 132 23 1, pc 132 24 1, pc 132 25 1, pc 132 26 3, pc 132 27 2, pc 132 28 2, pc 132 29 1, pc 132 30 2, pc 132 31 1, pc 132 32 2, pc 132 33 2, pc 132 34 1, pc 132 35 2, pc 132 36 2, pc 132 37 1, pc 132 38 2, pc 132 39 1, pc 132 40 1, pc 132 41 1, pc 132 42 1, pc 132 43 2, pc 132 44 2, pc 132 45 1, pc 132 46 5, pc 132 47 3, pc 132 48 4, pc 132 49 2, pc 132 50 1, pc 132 51 3, pc 132 52 2, pc 132 53 1, pc 132 54 1, pc 132 55 1, pc 132 56 3, pc 132 57 2, pc 132 58 3, pc 132 59 2, pc 132 60 6, pc 132 61 3, pc 132 62 2, pc 132 63 2, pc 132 64 1, pc 132 65 3, pc 132 66 2, pc 132 67 3, pc 132 68 1, pc 132 69 1, pc 132 70 3, pc 132 71 2, pc 132 72 1, pc 132 73 1, pc 132 74 2, pc 132 75 1, pc 132 76 2, pc 132 77 1, pc 132 78 1, pc 132 79 1, pc 132 80 1, pc 132 81 1, pc 132 82 1, pc 132 83 1, pc 132 84 2, pc 132 85 4, pc 132 86 5, pc 132 87 1, pc 132 88 3, pc 132 89 2, pc 132 90 2, pc 132 91 1, pc 132 92 1, pc 133 0 2, pc 134 0 5, pc 134 2 1, pc 134 3 3, pc 134 4 1, pc 135 0 2, pc 135 2 3, pc 136 0 1, pc 137 0 4, pc 137 2 1, pc 137 3 3, pc 137 4 1, pc 138 0 1, pc 143 0 1, pc 143 2 1, pc 144 0 1, pc 145 0 1, pc 145 2 1, pc 145 3 1, pc 146 0 1, pc 147 0 2, pc 148 0 1, pc 148 2 1, pc 148 3 1, pc 149 0 1, pc 149 2 1, pc 149 3 1, pc 150 0 1, pc 150 2 1, pc 151 0 1, pc 152 0 1, pc 153 0 1, pc 154 0 2, pc 154 2 1, pc 154 3 1, pc 155 0 1, pc 156 0 2, pc 157 0 2, pc 157 2 1, pc 157 3 1, pc 157 4 1, pc 157 5 1, pc 157 6 1, pc 157 7 2, pc 157 8 1, pc 157 9 1, pc 157 10 2, pc 157 11 1, pc 158 0 1, pc 159 0 1, pc 160 0 1, pc 161 0 1, pc 162 0 1, pc 163 0 1]

def law_327ac0000000231ItemCounts : List ItemCount := [ic 2 0 17 3, ic 4 0 1 4, ic 5 0 1 6, ic 8 0 1 3, ic 10 0 4 3, ic 10 0 5 5, ic 10 0 6 3, ic 15 0 1 2, ic 16 0 2 4, ic 20 0 1 7, ic 30 0 1 2, ic 34 0 1 3, ic 34 0 2 2, ic 35 0 1 3, ic 35 2 1 3, ic 39 0 1 5, ic 47 0 2 7, ic 47 2 2 3, ic 48 0 1 6, ic 54 0 2 2, ic 59 0 1 4, ic 71 3 1 3, ic 71 5 1 4, ic 76 0 1 5, ic 82 0 2 4, ic 82 2 1 2, ic 91 0 1 3, ic 92 0 1 3, ic 95 0 1 2, ic 96 0 3 6, ic 96 2 2 2, ic 99 3 1 2, ic 99 3 2 3, ic 99 3 3 4, ic 99 9 2 4, ic 99 13 1 5, ic 99 14 1 4, ic 99 15 1 4, ic 100 0 2 2, ic 101 0 1 5, ic 103 2 2 4, ic 104 0 1 2, ic 105 0 2 3, ic 106 0 2 2, ic 107 3 3 2, ic 110 0 1 2, ic 111 0 2 4, ic 111 7 2 5, ic 111 8 2 5, ic 112 0 1 6, ic 113 2 2 2, ic 119 0 1 2, ic 126 0 1 3, ic 129 4 1 2, ic 129 5 1 4, ic 131 0 1 4, ic 132 4 1 8, ic 132 9 1 2, ic 132 10 1 2, ic 132 11 1 3, ic 132 13 2 2, ic 132 13 5 2, ic 132 13 6 2, ic 132 16 2 2, ic 132 26 1 2, ic 132 26 2 3, ic 132 26 3 4, ic 132 32 2 4, ic 132 36 2 5, ic 132 39 1 5, ic 132 42 1 2, ic 132 45 1 3, ic 132 46 1 5, ic 132 53 1 5, ic 132 57 1 5, ic 132 57 2 2, ic 132 66 1 6, ic 132 70 2 3, ic 132 70 3 5, ic 132 76 2 4, ic 132 79 1 5, ic 132 81 1 4, ic 132 85 1 2, ic 132 85 4 2, ic 132 86 1 4, ic 132 86 2 6, ic 132 86 5 2, ic 132 90 1 3, ic 134 0 1 21, ic 135 0 1 35, ic 136 0 1 4, ic 137 0 3 4, ic 143 0 1 4, ic 143 2 1 2, ic 145 0 1 19, ic 145 2 1 2, ic 145 3 1 2, ic 146 0 1 3, ic 148 0 1 5, ic 148 2 1 2, ic 149 0 1 2, ic 150 0 1 19, ic 153 0 1 5, ic 154 0 1 21, ic 154 3 1 2, ic 155 0 1 6, ic 156 0 1 3, ic 157 0 1 18, ic 157 3 1 3, ic 157 4 1 2, ic 157 5 1 2, ic 157 7 1 4, ic 157 7 2 2, ic 157 9 1 19, ic 157 10 1 12, ic 157 11 1 3, ic 158 0 1 3, ic 159 0 1 2, ic 160 0 1 4, ic 161 0 1 6, ic 162 0 1 2]

def law_327ac0000000231Refs : List Ref := [
  mkRef 569 0 1 2 0 1 0,
]

def law_327ac0000000231DanglingRefs : List Ref := [
]

def law_327ac0000000231RefsOk : Bool := law_327ac0000000231Refs.all (refOkIn law_327ac0000000231Articles law_327ac0000000231ParaCounts law_327ac0000000231ItemCounts)

theorem law_327ac0000000231_refs_ok : law_327ac0000000231RefsOk = true := by native_decide
theorem law_327ac0000000231_dangling_refs_not_ok : law_327ac0000000231DanglingRefs.all (fun r => !(refOkIn law_327ac0000000231Articles law_327ac0000000231ParaCounts law_327ac0000000231ItemCounts r)) = true := by native_decide
theorem law_327ac0000000231_refs_count : law_327ac0000000231Refs.length = 1 := by native_decide

-- 外部参照: 保険法 (平成二十年法律第五十六号)
def law_420ac0000000056Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0]

def law_420ac0000000056ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 1, pc 3 0 1, pc 4 0 1, pc 5 0 2, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 1, pc 10 0 1, pc 11 0 1, pc 12 0 1, pc 13 0 1, pc 14 0 1, pc 15 0 1, pc 16 0 1, pc 17 0 2, pc 18 0 2, pc 19 0 1, pc 20 0 2, pc 21 0 3, pc 22 0 3, pc 23 0 2, pc 24 0 1, pc 25 0 2, pc 26 0 1, pc 27 0 1, pc 28 0 4, pc 29 0 2, pc 30 0 1, pc 31 0 2, pc 32 0 1, pc 33 0 2, pc 34 0 2, pc 35 0 1, pc 36 0 1, pc 37 0 1, pc 38 0 1, pc 39 0 2, pc 40 0 2, pc 41 0 1, pc 42 0 1, pc 43 0 3, pc 44 0 2, pc 45 0 1, pc 46 0 1, pc 47 0 1, pc 48 0 1, pc 49 0 1, pc 50 0 1, pc 51 0 1, pc 52 0 3, pc 53 0 1, pc 54 0 1, pc 55 0 4, pc 56 0 2, pc 57 0 1, pc 58 0 2, pc 59 0 2, pc 60 0 3, pc 61 0 4, pc 62 0 2, pc 63 0 1, pc 64 0 1, pc 65 0 1, pc 66 0 1, pc 67 0 2, pc 68 0 2, pc 69 0 2, pc 70 0 1, pc 71 0 1, pc 72 0 3, pc 73 0 2, pc 74 0 2, pc 75 0 1, pc 76 0 1, pc 77 0 1, pc 78 0 1, pc 79 0 1, pc 80 0 1, pc 81 0 3, pc 82 0 1, pc 83 0 1, pc 84 0 4, pc 85 0 2, pc 86 0 1, pc 87 0 2, pc 88 0 2, pc 89 0 3, pc 90 0 4, pc 91 0 2, pc 92 0 1, pc 93 0 1, pc 94 0 1, pc 95 0 2, pc 96 0 2]

def law_420ac0000000056ItemCounts : List ItemCount := [ic 2 0 1 9, ic 6 0 1 12, ic 22 0 3 2, ic 23 0 1 2, ic 25 0 1 2, ic 28 0 2 3, ic 29 0 1 2, ic 30 0 1 3, ic 31 0 2 3, ic 32 0 1 2, ic 36 0 1 4, ic 40 0 1 11, ic 51 0 1 4, ic 55 0 2 3, ic 56 0 1 2, ic 57 0 1 3, ic 58 0 1 3, ic 59 0 2 3, ic 63 0 1 4, ic 64 0 1 2, ic 65 0 1 3, ic 69 0 1 11, ic 80 0 1 4, ic 84 0 2 3, ic 85 0 1 2, ic 86 0 1 3, ic 87 0 1 4, ic 88 0 2 3, ic 92 0 1 4, ic 93 0 1 2, ic 94 0 1 3]

def law_420ac0000000056Refs : List Ref := [
  mkRef 817 0 2 19 0 0 0,
  mkRef 817 0 2 19 0 0 0,
  mkRef 821 0 1 6 0 1 0,
  mkRef 821 0 1 6 0 1 0,
  mkRef 825 0 1 6 0 1 0,
  mkRef 829 0 1 28 0 2 0,
  mkRef 829 0 1 31 0 2 0,
]

def law_420ac0000000056DanglingRefs : List Ref := [
]

def law_420ac0000000056RefsOk : Bool := law_420ac0000000056Refs.all (refOkIn law_420ac0000000056Articles law_420ac0000000056ParaCounts law_420ac0000000056ItemCounts)

theorem law_420ac0000000056_refs_ok : law_420ac0000000056RefsOk = true := by native_decide
theorem law_420ac0000000056_dangling_refs_not_ok : law_420ac0000000056DanglingRefs.all (fun r => !(refOkIn law_420ac0000000056Articles law_420ac0000000056ParaCounts law_420ac0000000056ItemCounts r)) = true := by native_decide
theorem law_420ac0000000056_refs_count : law_420ac0000000056Refs.length = 7 := by native_decide

-- 外部参照: 民法 (明治二十九年法律第八十九号)
def minpoArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 32 2, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 98 2, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 121 2, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 213 2, aid 213 3, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 252 2, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 258 2, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 262 2, aid 262 3, aid 263 0, aid 264 0, aid 264 2, aid 264 3, aid 264 4, aid 264 5, aid 264 6, aid 264 7, aid 264 8, aid 264 9, aid 264 10, aid 264 11, aid 264 12, aid 264 13, aid 264 14, aid 265 0, aid 266 0, aid 267 0, aid 268 0, aid 269 0, aid 269 2, aid 270 0, aid 271 0, aid 272 0, aid 273 0, aid 274 0, aid 275 0, aid 276 0, aid 277 0, aid 278 0, aid 279 0, aid 280 0, aid 281 0, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 292 0, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0, aid 298 0, aid 299 0, aid 300 0, aid 301 0, aid 302 0, aid 303 0, aid 304 0, aid 305 0, aid 306 0, aid 307 0, aid 308 0, aid 308 2, aid 309 0, aid 310 0, aid 311 0, aid 312 0, aid 313 0, aid 314 0, aid 315 0, aid 316 0, aid 317 0, aid 318 0, aid 319 0, aid 320 0, aid 321 0, aid 322 0, aid 323 0, aid 324 0, aid 325 0, aid 326 0, aid 327 0, aid 328 0, aid 329 0, aid 330 0, aid 331 0, aid 332 0, aid 333 0, aid 334 0, aid 335 0, aid 336 0, aid 337 0, aid 338 0, aid 339 0, aid 340 0, aid 341 0, aid 342 0, aid 343 0, aid 344 0, aid 345 0, aid 346 0, aid 347 0, aid 348 0, aid 349 0, aid 350 0, aid 351 0, aid 352 0, aid 353 0, aid 354 0, aid 355 0, aid 356 0, aid 357 0, aid 358 0, aid 359 0, aid 360 0, aid 361 0, aid 362 0, aid 363 0, aid 364 0, aid 365 0, aid 366 0, aid 367 0, aid 369 0, aid 370 0, aid 371 0, aid 372 0, aid 373 0, aid 374 0, aid 375 0, aid 376 0, aid 377 0, aid 378 0, aid 379 0, aid 380 0, aid 381 0, aid 382 0, aid 383 0, aid 384 0, aid 385 0, aid 386 0, aid 387 0, aid 388 0, aid 389 0, aid 390 0, aid 391 0, aid 392 0, aid 393 0, aid 394 0, aid 395 0, aid 396 0, aid 397 0, aid 398 0, aid 398 2, aid 398 3, aid 398 4, aid 398 5, aid 398 6, aid 398 7, aid 398 8, aid 398 9, aid 398 10, aid 398 11, aid 398 12, aid 398 13, aid 398 14, aid 398 15, aid 398 16, aid 398 17, aid 398 18, aid 398 19, aid 398 20, aid 398 21, aid 398 22, aid 399 0, aid 400 0, aid 401 0, aid 402 0, aid 403 0, aid 404 0, aid 405 0, aid 406 0, aid 407 0, aid 408 0, aid 409 0, aid 410 0, aid 411 0, aid 412 0, aid 412 2, aid 413 0, aid 413 2, aid 414 0, aid 415 0, aid 416 0, aid 417 0, aid 417 2, aid 418 0, aid 419 0, aid 420 0, aid 421 0, aid 422 0, aid 422 2, aid 423 0, aid 423 2, aid 423 3, aid 423 4, aid 423 5, aid 423 6, aid 423 7, aid 424 0, aid 424 2, aid 424 3, aid 424 4, aid 424 5, aid 424 6, aid 424 7, aid 424 8, aid 424 9, aid 425 0, aid 425 2, aid 425 3, aid 425 4, aid 426 0, aid 427 0, aid 428 0, aid 429 0, aid 430 0, aid 431 0, aid 432 0, aid 433 0, aid 434 0, aid 435 0, aid 435 2, aid 436 0, aid 437 0, aid 438 0, aid 439 0, aid 440 0, aid 441 0, aid 442 0, aid 443 0, aid 444 0, aid 445 0, aid 446 0, aid 447 0, aid 448 0, aid 449 0, aid 450 0, aid 451 0, aid 452 0, aid 453 0, aid 454 0, aid 455 0, aid 456 0, aid 457 0, aid 458 0, aid 458 2, aid 458 3, aid 459 0, aid 459 2, aid 460 0, aid 461 0, aid 462 0, aid 463 0, aid 464 0, aid 465 0, aid 465 2, aid 465 3, aid 465 4, aid 465 5, aid 465 6, aid 465 7, aid 465 8, aid 465 9, aid 465 10, aid 466 0, aid 466 2, aid 466 3, aid 466 4, aid 466 5, aid 466 6, aid 467 0, aid 468 0, aid 469 0, aid 470 0, aid 471 0, aid 472 0, aid 472 2, aid 472 3, aid 472 4, aid 473 0, aid 474 0, aid 475 0, aid 476 0, aid 477 0, aid 478 0, aid 479 0, aid 480 0, aid 481 0, aid 482 0, aid 483 0, aid 484 0, aid 485 0, aid 486 0, aid 487 0, aid 488 0, aid 489 0, aid 490 0, aid 491 0, aid 492 0, aid 493 0, aid 494 0, aid 495 0, aid 496 0, aid 497 0, aid 498 0, aid 499 0, aid 500 0, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 512 0, aid 512 2, aid 513 0, aid 514 0, aid 515 0, aid 516 0, aid 518 0, aid 519 0, aid 520 0, aid 520 2, aid 520 3, aid 520 4, aid 520 5, aid 520 6, aid 520 7, aid 520 8, aid 520 9, aid 520 10, aid 520 11, aid 520 12, aid 520 13, aid 520 14, aid 520 15, aid 520 16, aid 520 17, aid 520 18, aid 520 19, aid 520 20, aid 521 0, aid 522 0, aid 523 0, aid 524 0, aid 525 0, aid 526 0, aid 527 0, aid 528 0, aid 529 0, aid 529 2, aid 529 3, aid 530 0, aid 531 0, aid 532 0, aid 533 0, aid 534 0, aid 536 0, aid 537 0, aid 538 0, aid 539 0, aid 539 2, aid 540 0, aid 541 0, aid 542 0, aid 543 0, aid 544 0, aid 545 0, aid 546 0, aid 547 0, aid 548 0, aid 548 2, aid 548 3, aid 548 4, aid 549 0, aid 550 0, aid 551 0, aid 552 0, aid 553 0, aid 554 0, aid 555 0, aid 556 0, aid 557 0, aid 558 0, aid 559 0, aid 560 0, aid 561 0, aid 562 0, aid 563 0, aid 564 0, aid 565 0, aid 566 0, aid 567 0, aid 568 0, aid 569 0, aid 570 0, aid 571 0, aid 572 0, aid 573 0, aid 574 0, aid 575 0, aid 576 0, aid 577 0, aid 578 0, aid 579 0, aid 580 0, aid 581 0, aid 582 0, aid 583 0, aid 584 0, aid 585 0, aid 586 0, aid 587 0, aid 587 2, aid 588 0, aid 589 0, aid 590 0, aid 591 0, aid 592 0, aid 593 0, aid 593 2, aid 594 0, aid 595 0, aid 596 0, aid 597 0, aid 598 0, aid 599 0, aid 600 0, aid 601 0, aid 602 0, aid 603 0, aid 604 0, aid 605 0, aid 605 2, aid 605 3, aid 605 4, aid 606 0, aid 607 0, aid 607 2, aid 608 0, aid 609 0, aid 610 0, aid 611 0, aid 612 0, aid 613 0, aid 614 0, aid 615 0, aid 616 0, aid 616 2, aid 617 0, aid 618 0, aid 619 0, aid 620 0, aid 621 0, aid 622 0, aid 622 2, aid 623 0, aid 624 0, aid 624 2, aid 625 0, aid 626 0, aid 627 0, aid 628 0, aid 629 0, aid 630 0, aid 631 0, aid 632 0, aid 633 0, aid 634 0, aid 635 0, aid 636 0, aid 637 0, aid 638 0, aid 641 0, aid 642 0, aid 643 0, aid 644 0, aid 644 2, aid 645 0, aid 646 0, aid 647 0, aid 648 0, aid 648 2, aid 649 0, aid 650 0, aid 651 0, aid 652 0, aid 653 0, aid 654 0, aid 655 0, aid 656 0, aid 657 0, aid 657 2, aid 658 0, aid 659 0, aid 660 0, aid 661 0, aid 662 0, aid 663 0, aid 664 0, aid 664 2, aid 665 0, aid 665 2, aid 666 0, aid 667 0, aid 667 2, aid 667 3, aid 668 0, aid 669 0, aid 670 0, aid 670 2, aid 671 0, aid 672 0, aid 673 0, aid 674 0, aid 675 0, aid 676 0, aid 677 0, aid 677 2, aid 678 0, aid 679 0, aid 680 0, aid 680 2, aid 681 0, aid 682 0, aid 683 0, aid 684 0, aid 685 0, aid 686 0, aid 687 0, aid 688 0, aid 689 0, aid 690 0, aid 691 0, aid 692 0, aid 693 0, aid 694 0, aid 695 0, aid 696 0, aid 697 0, aid 698 0, aid 699 0, aid 700 0, aid 701 0, aid 702 0, aid 703 0, aid 704 0, aid 705 0, aid 706 0, aid 707 0, aid 708 0, aid 709 0, aid 710 0, aid 711 0, aid 712 0, aid 713 0, aid 714 0, aid 715 0, aid 716 0, aid 717 0, aid 718 0, aid 719 0, aid 720 0, aid 721 0, aid 722 0, aid 723 0, aid 724 0, aid 724 2, aid 725 0, aid 726 0, aid 727 0, aid 728 0, aid 729 0, aid 730 0, aid 731 0, aid 732 0, aid 733 0, aid 734 0, aid 735 0, aid 736 0, aid 737 0, aid 738 0, aid 739 0, aid 740 0, aid 741 0, aid 742 0, aid 743 0, aid 744 0, aid 745 0, aid 746 0, aid 747 0, aid 748 0, aid 749 0, aid 750 0, aid 751 0, aid 752 0, aid 753 0, aid 755 0, aid 756 0, aid 757 0, aid 758 0, aid 759 0, aid 760 0, aid 761 0, aid 762 0, aid 763 0, aid 764 0, aid 765 0, aid 766 0, aid 766 2, aid 766 3, aid 767 0, aid 768 0, aid 769 0, aid 770 0, aid 771 0, aid 772 0, aid 773 0, aid 774 0, aid 775 0, aid 776 0, aid 777 0, aid 778 0, aid 778 2, aid 778 3, aid 778 4, aid 779 0, aid 780 0, aid 781 0, aid 782 0, aid 783 0, aid 784 0, aid 785 0, aid 786 0, aid 787 0, aid 788 0, aid 789 0, aid 790 0, aid 791 0, aid 792 0, aid 793 0, aid 794 0, aid 795 0, aid 796 0, aid 797 0, aid 798 0, aid 799 0, aid 800 0, aid 801 0, aid 802 0, aid 803 0, aid 804 0, aid 805 0, aid 806 0, aid 806 2, aid 806 3, aid 807 0, aid 808 0, aid 809 0, aid 810 0, aid 811 0, aid 811 2, aid 812 0, aid 813 0, aid 814 0, aid 815 0, aid 816 0, aid 817 0, aid 817 2, aid 817 3, aid 817 4, aid 817 5, aid 817 6, aid 817 7, aid 817 8, aid 817 9, aid 817 10, aid 817 11, aid 817 12, aid 817 13, aid 818 0, aid 819 0, aid 820 0, aid 821 0, aid 822 0, aid 823 0, aid 824 0, aid 824 2, aid 824 3, aid 825 0, aid 826 0, aid 827 0, aid 828 0, aid 829 0, aid 830 0, aid 831 0, aid 832 0, aid 833 0, aid 834 0, aid 834 2, aid 835 0, aid 836 0, aid 837 0, aid 838 0, aid 839 0, aid 840 0, aid 841 0, aid 842 0, aid 843 0, aid 844 0, aid 845 0, aid 846 0, aid 847 0, aid 848 0, aid 849 0, aid 850 0, aid 851 0, aid 852 0, aid 853 0, aid 854 0, aid 855 0, aid 856 0, aid 857 0, aid 857 2, aid 858 0, aid 859 0, aid 859 2, aid 859 3, aid 860 0, aid 860 2, aid 860 3, aid 861 0, aid 862 0, aid 863 0, aid 864 0, aid 865 0, aid 866 0, aid 867 0, aid 868 0, aid 869 0, aid 870 0, aid 871 0, aid 872 0, aid 873 0, aid 873 2, aid 874 0, aid 875 0, aid 876 0, aid 876 2, aid 876 3, aid 876 4, aid 876 5, aid 876 6, aid 876 7, aid 876 8, aid 876 9, aid 876 10, aid 877 0, aid 878 0, aid 879 0, aid 880 0, aid 881 0, aid 882 0, aid 883 0, aid 884 0, aid 885 0, aid 886 0, aid 887 0, aid 888 0, aid 889 0, aid 890 0, aid 891 0, aid 892 0, aid 893 0, aid 894 0, aid 895 0, aid 896 0, aid 897 0, aid 897 2, aid 898 0, aid 899 0, aid 899 2, aid 900 0, aid 901 0, aid 902 0, aid 902 2, aid 903 0, aid 904 0, aid 904 2, aid 904 3, aid 905 0, aid 906 0, aid 906 2, aid 907 0, aid 908 0, aid 909 0, aid 909 2, aid 910 0, aid 911 0, aid 912 0, aid 913 0, aid 914 0, aid 915 0, aid 916 0, aid 917 0, aid 918 0, aid 919 0, aid 920 0, aid 921 0, aid 922 0, aid 923 0, aid 924 0, aid 925 0, aid 926 0, aid 927 0, aid 928 0, aid 929 0, aid 930 0, aid 931 0, aid 932 0, aid 933 0, aid 934 0, aid 935 0, aid 936 0, aid 937 0, aid 938 0, aid 939 0, aid 940 0, aid 941 0, aid 942 0, aid 943 0, aid 944 0, aid 945 0, aid 946 0, aid 947 0, aid 948 0, aid 949 0, aid 950 0, aid 951 0, aid 952 0, aid 953 0, aid 954 0, aid 955 0, aid 956 0, aid 957 0, aid 958 0, aid 958 2, aid 959 0, aid 960 0, aid 961 0, aid 962 0, aid 963 0, aid 964 0, aid 965 0, aid 966 0, aid 967 0, aid 968 0, aid 969 0, aid 969 2, aid 970 0, aid 971 0, aid 972 0, aid 973 0, aid 974 0, aid 975 0, aid 976 0, aid 977 0, aid 978 0, aid 979 0, aid 980 0, aid 981 0, aid 982 0, aid 983 0, aid 984 0, aid 985 0, aid 986 0, aid 987 0, aid 988 0, aid 989 0, aid 990 0, aid 991 0, aid 992 0, aid 993 0, aid 994 0, aid 995 0, aid 996 0, aid 997 0, aid 998 0, aid 999 0, aid 1000 0, aid 1001 0, aid 1002 0, aid 1003 0, aid 1004 0, aid 1005 0, aid 1006 0, aid 1007 0, aid 1008 0, aid 1009 0, aid 1010 0, aid 1011 0, aid 1012 0, aid 1013 0, aid 1014 0, aid 1015 0, aid 1016 0, aid 1017 0, aid 1018 0, aid 1019 0, aid 1020 0, aid 1021 0, aid 1022 0, aid 1023 0, aid 1024 0, aid 1025 0, aid 1026 0, aid 1027 0, aid 1028 0, aid 1029 0, aid 1030 0, aid 1031 0, aid 1032 0, aid 1033 0, aid 1034 0, aid 1035 0, aid 1036 0, aid 1037 0, aid 1038 0, aid 1039 0, aid 1040 0, aid 1041 0, aid 1042 0, aid 1043 0, aid 1044 0, aid 1045 0, aid 1046 0, aid 1047 0, aid 1048 0, aid 1049 0, aid 1050 0]

def minpoParaCounts : List ParaCount := [pc 1 0 3, pc 2 0 1, pc 3 0 2, pc 3 2 1, pc 4 0 1, pc 5 0 3, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 1, pc 10 0 1, pc 11 0 1, pc 12 0 1, pc 13 0 4, pc 14 0 2, pc 15 0 3, pc 16 0 1, pc 17 0 4, pc 18 0 3, pc 19 0 2, pc 20 0 4, pc 21 0 1, pc 22 0 1, pc 23 0 2, pc 24 0 1, pc 25 0 2, pc 26 0 1, pc 27 0 3, pc 28 0 1, pc 29 0 2, pc 30 0 2, pc 31 0 1, pc 32 0 2, pc 32 2 1, pc 33 0 2, pc 34 0 1, pc 35 0 2, pc 36 0 1, pc 37 0 8, pc 38 0 1, pc 85 0 1, pc 86 0 2, pc 87 0 2, pc 88 0 2, pc 89 0 2, pc 90 0 1, pc 91 0 1, pc 92 0 1, pc 93 0 2, pc 94 0 2, pc 95 0 4, pc 96 0 3, pc 97 0 3, pc 98 0 5, pc 98 2 1, pc 99 0 2, pc 100 0 1, pc 101 0 3, pc 102 0 1, pc 103 0 1, pc 104 0 1, pc 105 0 1, pc 106 0 2, pc 107 0 1, pc 108 0 2, pc 109 0 2, pc 110 0 1, pc 111 0 2, pc 112 0 2, pc 113 0 2, pc 114 0 1, pc 115 0 1, pc 116 0 1, pc 117 0 2, pc 118 0 1, pc 119 0 1, pc 120 0 2, pc 121 0 1, pc 121 2 3, pc 122 0 1, pc 123 0 1, pc 124 0 2, pc 125 0 1, pc 126 0 1, pc 127 0 3, pc 128 0 1, pc 129 0 1, pc 130 0 2, pc 131 0 3, pc 132 0 1, pc 133 0 2, pc 134 0 1, pc 135 0 2, pc 136 0 2, pc 137 0 1, pc 138 0 1, pc 139 0 1, pc 140 0 1, pc 141 0 1, pc 142 0 1, pc 143 0 2, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 2, pc 148 0 2, pc 149 0 1, pc 150 0 2, pc 151 0 5, pc 152 0 2, pc 153 0 3, pc 154 0 1, pc 155 0 1, pc 158 0 2, pc 159 0 1, pc 160 0 1, pc 161 0 1, pc 162 0 2, pc 163 0 1, pc 164 0 1, pc 165 0 1, pc 166 0 3, pc 167 0 1, pc 168 0 2, pc 169 0 2, pc 170 0 1, pc 175 0 1, pc 176 0 1, pc 177 0 1, pc 178 0 1, pc 179 0 3, pc 180 0 1, pc 181 0 1, pc 182 0 2, pc 183 0 1, pc 184 0 1, pc 185 0 1, pc 186 0 2, pc 187 0 2, pc 188 0 1, pc 189 0 2, pc 190 0 2, pc 191 0 1, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 1, pc 196 0 2, pc 197 0 1, pc 198 0 1, pc 199 0 1, pc 200 0 2, pc 201 0 3, pc 202 0 2, pc 203 0 1, pc 204 0 2, pc 205 0 1, pc 206 0 1, pc 207 0 1, pc 208 0 1, pc 209 0 4, pc 210 0 2, pc 211 0 2, pc 212 0 1, pc 213 0 2, pc 213 2 7, pc 213 3 2, pc 214 0 1, pc 215 0 1, pc 216 0 1, pc 217 0 1, pc 218 0 1, pc 219 0 3, pc 220 0 1, pc 221 0 2, pc 222 0 3, pc 223 0 1, pc 224 0 1, pc 225 0 2, pc 226 0 1, pc 227 0 1, pc 228 0 1, pc 229 0 1, pc 230 0 2, pc 231 0 2, pc 232 0 1, pc 233 0 4, pc 234 0 2, pc 235 0 2, pc 236 0 1, pc 237 0 2, pc 238 0 1, pc 239 0 2, pc 240 0 1, pc 241 0 1, pc 242 0 1, pc 243 0 1, pc 244 0 1, pc 245 0 1, pc 246 0 2, pc 247 0 2, pc 248 0 1, pc 249 0 3, pc 250 0 1, pc 251 0 2, pc 252 0 5, pc 252 2 4, pc 253 0 2, pc 254 0 1, pc 255 0 1, pc 256 0 2, pc 257 0 1, pc 258 0 4, pc 258 2 3, pc 259 0 2, pc 260 0 2, pc 261 0 1, pc 262 0 4, pc 262 2 5, pc 262 3 4, pc 263 0 1, pc 264 0 1, pc 264 2 4, pc 264 3 2, pc 264 4 1, pc 264 5 2, pc 264 6 2, pc 264 7 2, pc 264 8 5, pc 264 9 3, pc 264 10 3, pc 264 11 2, pc 264 12 2, pc 264 13 2, pc 264 14 4, pc 265 0 1, pc 266 0 2, pc 267 0 1, pc 268 0 2, pc 269 0 2, pc 269 2 2, pc 270 0 1, pc 271 0 1, pc 272 0 1, pc 273 0 1, pc 274 0 1, pc 275 0 1, pc 276 0 1, pc 277 0 1, pc 278 0 3, pc 279 0 1, pc 280 0 1, pc 281 0 2, pc 282 0 2, pc 283 0 1, pc 284 0 3, pc 285 0 2, pc 286 0 1, pc 287 0 1, pc 288 0 2, pc 289 0 1, pc 290 0 1, pc 291 0 1, pc 292 0 1, pc 293 0 1, pc 294 0 1, pc 295 0 2, pc 296 0 1, pc 297 0 2, pc 298 0 3, pc 299 0 2, pc 300 0 1, pc 301 0 1, pc 302 0 1, pc 303 0 1, pc 304 0 2, pc 305 0 1, pc 306 0 1, pc 307 0 2, pc 308 0 1, pc 308 2 1, pc 309 0 2, pc 310 0 1, pc 311 0 1, pc 312 0 1, pc 313 0 2, pc 314 0 1, pc 315 0 1, pc 316 0 1, pc 317 0 1, pc 318 0 1, pc 319 0 1, pc 320 0 1, pc 321 0 1, pc 322 0 1, pc 323 0 1, pc 324 0 1, pc 325 0 1, pc 326 0 1, pc 327 0 2, pc 328 0 1, pc 329 0 2, pc 330 0 3, pc 331 0 2, pc 332 0 1, pc 333 0 1, pc 334 0 1, pc 335 0 4, pc 336 0 1, pc 337 0 1, pc 338 0 2, pc 339 0 1, pc 340 0 1, pc 341 0 1, pc 342 0 1, pc 343 0 1, pc 344 0 1, pc 345 0 1, pc 346 0 1, pc 347 0 1, pc 348 0 1, pc 349 0 1, pc 350 0 1, pc 351 0 1, pc 352 0 1, pc 353 0 1, pc 354 0 1, pc 355 0 1, pc 356 0 1, pc 357 0 1, pc 358 0 1, pc 359 0 1, pc 360 0 2, pc 361 0 1, pc 362 0 2, pc 363 0 1, pc 364 0 1, pc 365 0 1, pc 366 0 4, pc 367 0 1, pc 369 0 2, pc 370 0 1, pc 371 0 1, pc 372 0 1, pc 373 0 1, pc 374 0 2, pc 375 0 2, pc 376 0 2, pc 377 0 2, pc 378 0 1, pc 379 0 1, pc 380 0 1, pc 381 0 1, pc 382 0 1, pc 383 0 1, pc 384 0 1, pc 385 0 1, pc 386 0 1, pc 387 0 2, pc 388 0 1, pc 389 0 2, pc 390 0 1, pc 391 0 1, pc 392 0 2, pc 393 0 1, pc 394 0 2, pc 395 0 2, pc 396 0 1, pc 397 0 1, pc 398 0 1, pc 398 2 3, pc 398 3 2, pc 398 4 3, pc 398 5 1, pc 398 6 4, pc 398 7 4, pc 398 8 4, pc 398 9 5, pc 398 10 3, pc 398 11 2, pc 398 12 3, pc 398 13 1, pc 398 14 2, pc 398 15 1, pc 398 16 1, pc 398 17 2, pc 398 18 1, pc 398 19 3, pc 398 20 2, pc 398 21 2, pc 398 22 3, pc 399 0 1, pc 400 0 1, pc 401 0 2, pc 402 0 3, pc 403 0 1, pc 404 0 5, pc 405 0 1, pc 406 0 1, pc 407 0 2, pc 408 0 1, pc 409 0 2, pc 410 0 1, pc 411 0 1, pc 412 0 3, pc 412 2 2, pc 413 0 2, pc 413 2 2, pc 414 0 2, pc 415 0 2, pc 416 0 2, pc 417 0 1, pc 417 2 2, pc 418 0 1, pc 419 0 3, pc 420 0 3, pc 421 0 1, pc 422 0 1, pc 422 2 1, pc 423 0 3, pc 423 2 1, pc 423 3 1, pc 423 4 1, pc 423 5 1, pc 423 6 1, pc 423 7 1, pc 424 0 4, pc 424 2 1, pc 424 3 2, pc 424 4 1, pc 424 5 1, pc 424 6 2, pc 424 7 2, pc 424 8 2, pc 424 9 2, pc 425 0 1, pc 425 2 1, pc 425 3 1, pc 425 4 1, pc 426 0 1, pc 427 0 1, pc 428 0 1, pc 429 0 1, pc 430 0 1, pc 431 0 1, pc 432 0 1, pc 433 0 1, pc 434 0 1, pc 435 0 1, pc 435 2 1, pc 436 0 1, pc 437 0 1, pc 438 0 1, pc 439 0 2, pc 440 0 1, pc 441 0 1, pc 442 0 2, pc 443 0 2, pc 444 0 3, pc 445 0 1, pc 446 0 3, pc 447 0 2, pc 448 0 2, pc 449 0 1, pc 450 0 3, pc 451 0 1, pc 452 0 1, pc 453 0 1, pc 454 0 1, pc 455 0 1, pc 456 0 1, pc 457 0 3, pc 458 0 1, pc 458 2 1, pc 458 3 3, pc 459 0 2, pc 459 2 3, pc 460 0 1, pc 461 0 2, pc 462 0 3, pc 463 0 3, pc 464 0 1, pc 465 0 2, pc 465 2 3, pc 465 3 4, pc 465 4 2, pc 465 5 3, pc 465 6 3, pc 465 7 3, pc 465 8 2, pc 465 9 1, pc 465 10 3, pc 466 0 4, pc 466 2 3, pc 466 3 1, pc 466 4 2, pc 466 5 2, pc 466 6 3, pc 467 0 2, pc 468 0 2, pc 469 0 3, pc 470 0 4, pc 471 0 2, pc 472 0 3, pc 472 2 2, pc 472 3 1, pc 472 4 5, pc 473 0 1, pc 474 0 4, pc 475 0 1, pc 476 0 1, pc 477 0 1, pc 478 0 1, pc 479 0 1, pc 480 0 1, pc 481 0 2, pc 482 0 1, pc 483 0 1, pc 484 0 2, pc 485 0 1, pc 486 0 2, pc 487 0 1, pc 488 0 4, pc 489 0 2, pc 490 0 1, pc 491 0 1, pc 492 0 1, pc 493 0 1, pc 494 0 2, pc 495 0 3, pc 496 0 2, pc 497 0 1, pc 498 0 2, pc 499 0 1, pc 500 0 1, pc 501 0 3, pc 502 0 4, pc 503 0 2, pc 504 0 2, pc 505 0 2, pc 506 0 2, pc 507 0 1, pc 508 0 1, pc 509 0 1, pc 510 0 1, pc 511 0 2, pc 512 0 3, pc 512 2 1, pc 513 0 1, pc 514 0 2, pc 515 0 2, pc 516 0 1, pc 518 0 2, pc 519 0 1, pc 520 0 1, pc 520 2 1, pc 520 3 1, pc 520 4 1, pc 520 5 1, pc 520 6 1, pc 520 7 1, pc 520 8 1, pc 520 9 1, pc 520 10 1, pc 520 11 1, pc 520 12 1, pc 520 13 1, pc 520 14 1, pc 520 15 1, pc 520 16 1, pc 520 17 1, pc 520 18 1, pc 520 19 2, pc 520 20 1, pc 521 0 2, pc 522 0 2, pc 523 0 2, pc 524 0 1, pc 525 0 3, pc 526 0 1, pc 527 0 1, pc 528 0 1, pc 529 0 1, pc 529 2 2, pc 529 3 1, pc 530 0 2, pc 531 0 3, pc 532 0 4, pc 533 0 1, pc 534 0 1, pc 536 0 2, pc 537 0 3, pc 538 0 2, pc 539 0 1, pc 539 2 1, pc 540 0 2, pc 541 0 1, pc 542 0 2, pc 543 0 1, pc 544 0 2, pc 545 0 4, pc 546 0 1, pc 547 0 1, pc 548 0 1, pc 548 2 2, pc 548 3 2, pc 548 4 4, pc 549 0 1, pc 550 0 1, pc 551 0 2, pc 552 0 1, pc 553 0 1, pc 554 0 1, pc 555 0 1, pc 556 0 2, pc 557 0 2, pc 558 0 1, pc 559 0 1, pc 560 0 1, pc 561 0 1, pc 562 0 2, pc 563 0 3, pc 564 0 1, pc 565 0 1, pc 566 0 1, pc 567 0 2, pc 568 0 4, pc 569 0 2, pc 570 0 1, pc 571 0 1, pc 572 0 1, pc 573 0 1, pc 574 0 1, pc 575 0 2, pc 576 0 1, pc 577 0 2, pc 578 0 1, pc 579 0 1, pc 580 0 3, pc 581 0 2, pc 582 0 1, pc 583 0 2, pc 584 0 1, pc 585 0 2, pc 586 0 2, pc 587 0 1, pc 587 2 4, pc 588 0 1, pc 589 0 2, pc 590 0 2, pc 591 0 3, pc 592 0 1, pc 593 0 1, pc 593 2 1, pc 594 0 3, pc 595 0 2, pc 596 0 1, pc 597 0 3, pc 598 0 3, pc 599 0 3, pc 600 0 2, pc 601 0 1, pc 602 0 1, pc 603 0 1, pc 604 0 2, pc 605 0 1, pc 605 2 4, pc 605 3 1, pc 605 4 1, pc 606 0 2, pc 607 0 1, pc 607 2 1, pc 608 0 2, pc 609 0 1, pc 610 0 1, pc 611 0 2, pc 612 0 2, pc 613 0 3, pc 614 0 1, pc 615 0 1, pc 616 0 1, pc 616 2 1, pc 617 0 2, pc 618 0 1, pc 619 0 2, pc 620 0 1, pc 621 0 1, pc 622 0 1, pc 622 2 2, pc 623 0 1, pc 624 0 2, pc 624 2 1, pc 625 0 3, pc 626 0 2, pc 627 0 3, pc 628 0 1, pc 629 0 2, pc 630 0 1, pc 631 0 1, pc 632 0 1, pc 633 0 1, pc 634 0 1, pc 635 0 1, pc 636 0 1, pc 637 0 2, pc 638 0 1, pc 641 0 1, pc 642 0 3, pc 643 0 1, pc 644 0 1, pc 644 2 2, pc 645 0 1, pc 646 0 2, pc 647 0 1, pc 648 0 3, pc 648 2 2, pc 649 0 1, pc 650 0 3, pc 651 0 2, pc 652 0 1, pc 653 0 1, pc 654 0 1, pc 655 0 1, pc 656 0 1, pc 657 0 1, pc 657 2 3, pc 658 0 3, pc 659 0 1, pc 660 0 3, pc 661 0 1, pc 662 0 2, pc 663 0 2, pc 664 0 1, pc 664 2 2, pc 665 0 1, pc 665 2 3, pc 666 0 3, pc 667 0 2, pc 667 2 2, pc 667 3 1, pc 668 0 1, pc 669 0 1, pc 670 0 5, pc 670 2 3, pc 671 0 1, pc 672 0 2, pc 673 0 1, pc 674 0 2, pc 675 0 2, pc 676 0 3, pc 677 0 1, pc 677 2 2, pc 678 0 2, pc 679 0 1, pc 680 0 1, pc 680 2 2, pc 681 0 3, pc 682 0 1, pc 683 0 1, pc 684 0 1, pc 685 0 2, pc 686 0 1, pc 687 0 1, pc 688 0 3, pc 689 0 1, pc 690 0 1, pc 691 0 2, pc 692 0 1, pc 693 0 2, pc 694 0 1, pc 695 0 1, pc 696 0 1, pc 697 0 2, pc 698 0 1, pc 699 0 1, pc 700 0 1, pc 701 0 1, pc 702 0 3, pc 703 0 1, pc 704 0 1, pc 705 0 1, pc 706 0 1, pc 707 0 2, pc 708 0 1, pc 709 0 1, pc 710 0 1, pc 711 0 1, pc 712 0 1, pc 713 0 1, pc 714 0 2, pc 715 0 3, pc 716 0 1, pc 717 0 3, pc 718 0 2, pc 719 0 2, pc 720 0 2, pc 721 0 1, pc 722 0 2, pc 723 0 1, pc 724 0 1, pc 724 2 1, pc 725 0 1, pc 726 0 2, pc 727 0 1, pc 728 0 2, pc 729 0 1, pc 730 0 1, pc 731 0 1, pc 732 0 1, pc 733 0 1, pc 734 0 2, pc 735 0 1, pc 736 0 1, pc 737 0 1, pc 738 0 1, pc 739 0 2, pc 740 0 1, pc 741 0 1, pc 742 0 1, pc 743 0 1, pc 744 0 2, pc 745 0 2, pc 746 0 1, pc 747 0 2, pc 748 0 3, pc 749 0 1, pc 750 0 1, pc 751 0 2, pc 752 0 1, pc 753 0 1, pc 755 0 1, pc 756 0 1, pc 757 0 1, pc 758 0 3, pc 759 0 1, pc 760 0 1, pc 761 0 1, pc 762 0 2, pc 763 0 1, pc 764 0 1, pc 765 0 2, pc 766 0 4, pc 766 2 2, pc 766 3 3, pc 767 0 2, pc 768 0 3, pc 769 0 2, pc 770 0 2, pc 771 0 1, pc 772 0 4, pc 773 0 1, pc 774 0 5, pc 775 0 2, pc 776 0 1, pc 777 0 1, pc 778 0 1, pc 778 2 4, pc 778 3 1, pc 778 4 1, pc 779 0 1, pc 780 0 1, pc 781 0 2, pc 782 0 1, pc 783 0 3, pc 784 0 1, pc 785 0 1, pc 786 0 4, pc 787 0 1, pc 788 0 1, pc 789 0 3, pc 790 0 2, pc 791 0 4, pc 792 0 1, pc 793 0 1, pc 794 0 1, pc 795 0 1, pc 796 0 1, pc 797 0 4, pc 798 0 1, pc 799 0 1, pc 800 0 1, pc 801 0 1, pc 802 0 1, pc 803 0 1, pc 804 0 1, pc 805 0 1, pc 806 0 3, pc 806 2 2, pc 806 3 2, pc 807 0 1, pc 808 0 2, pc 809 0 1, pc 810 0 1, pc 811 0 6, pc 811 2 1, pc 812 0 1, pc 813 0 2, pc 814 0 2, pc 815 0 1, pc 816 0 2, pc 817 0 1, pc 817 2 2, pc 817 3 2, pc 817 4 1, pc 817 5 3, pc 817 6 1, pc 817 7 1, pc 817 8 2, pc 817 9 1, pc 817 10 2, pc 817 11 1, pc 817 12 2, pc 817 13 5, pc 818 0 3, pc 819 0 8, pc 820 0 1, pc 821 0 1, pc 822 0 1, pc 823 0 2, pc 824 0 1, pc 824 2 3, pc 824 3 2, pc 825 0 1, pc 826 0 2, pc 827 0 1, pc 828 0 1, pc 829 0 1, pc 830 0 4, pc 831 0 1, pc 832 0 2, pc 833 0 1, pc 834 0 1, pc 834 2 2, pc 835 0 1, pc 836 0 1, pc 837 0 2, pc 838 0 1, pc 839 0 2, pc 840 0 3, pc 841 0 1, pc 842 0 1, pc 843 0 4, pc 844 0 1, pc 845 0 1, pc 846 0 1, pc 847 0 1, pc 848 0 1, pc 849 0 1, pc 850 0 1, pc 851 0 1, pc 852 0 1, pc 853 0 2, pc 854 0 1, pc 855 0 2, pc 856 0 1, pc 857 0 1, pc 857 2 5, pc 858 0 1, pc 859 0 2, pc 859 2 3, pc 859 3 1, pc 860 0 1, pc 860 2 4, pc 860 3 3, pc 861 0 2, pc 862 0 1, pc 863 0 2, pc 864 0 1, pc 865 0 2, pc 866 0 2, pc 867 0 2, pc 868 0 1, pc 869 0 1, pc 870 0 1, pc 871 0 1, pc 872 0 2, pc 873 0 2, pc 873 2 1, pc 874 0 1, pc 875 0 2, pc 876 0 1, pc 876 2 3, pc 876 3 2, pc 876 4 3, pc 876 5 3, pc 876 6 1, pc 876 7 3, pc 876 8 2, pc 876 9 2, pc 876 10 2, pc 877 0 3, pc 878 0 1, pc 879 0 1, pc 880 0 1, pc 881 0 1, pc 882 0 1, pc 883 0 1, pc 884 0 1, pc 885 0 1, pc 886 0 2, pc 887 0 3, pc 888 0 1, pc 889 0 2, pc 890 0 1, pc 891 0 1, pc 892 0 1, pc 893 0 1, pc 894 0 2, pc 895 0 2, pc 896 0 1, pc 897 0 2, pc 897 2 2, pc 898 0 2, pc 899 0 1, pc 899 2 2, pc 900 0 1, pc 901 0 2, pc 902 0 2, pc 902 2 1, pc 903 0 4, pc 904 0 1, pc 904 2 4, pc 904 3 1, pc 905 0 2, pc 906 0 1, pc 906 2 2, pc 907 0 2, pc 908 0 5, pc 909 0 1, pc 909 2 1, pc 910 0 1, pc 911 0 1, pc 912 0 2, pc 913 0 1, pc 914 0 1, pc 915 0 2, pc 916 0 1, pc 917 0 1, pc 918 0 1, pc 919 0 4, pc 920 0 1, pc 921 0 1, pc 922 0 1, pc 923 0 1, pc 924 0 1, pc 925 0 1, pc 926 0 2, pc 927 0 4, pc 928 0 1, pc 929 0 1, pc 930 0 2, pc 931 0 1, pc 932 0 1, pc 933 0 1, pc 934 0 3, pc 935 0 1, pc 936 0 3, pc 937 0 1, pc 938 0 1, pc 939 0 1, pc 940 0 2, pc 941 0 3, pc 942 0 1, pc 943 0 2, pc 944 0 2, pc 945 0 1, pc 946 0 1, pc 947 0 3, pc 948 0 1, pc 949 0 1, pc 950 0 2, pc 951 0 1, pc 952 0 2, pc 953 0 1, pc 954 0 1, pc 955 0 1, pc 956 0 2, pc 957 0 2, pc 958 0 1, pc 958 2 2, pc 959 0 1, pc 960 0 1, pc 961 0 1, pc 962 0 1, pc 963 0 1, pc 964 0 1, pc 965 0 1, pc 966 0 2, pc 967 0 1, pc 968 0 3, pc 969 0 3, pc 969 2 2, pc 970 0 2, pc 971 0 1, pc 972 0 3, pc 973 0 2, pc 974 0 1, pc 975 0 1, pc 976 0 5, pc 977 0 1, pc 978 0 1, pc 979 0 4, pc 980 0 1, pc 981 0 1, pc 982 0 1, pc 983 0 1, pc 984 0 1, pc 985 0 2, pc 986 0 2, pc 987 0 1, pc 988 0 1, pc 989 0 2, pc 990 0 1, pc 991 0 1, pc 992 0 1, pc 993 0 2, pc 994 0 2, pc 995 0 1, pc 996 0 1, pc 997 0 2, pc 998 0 1, pc 999 0 2, pc 1000 0 1, pc 1001 0 2, pc 1002 0 2, pc 1003 0 1, pc 1004 0 3, pc 1005 0 1, pc 1006 0 3, pc 1007 0 2, pc 1008 0 1, pc 1009 0 1, pc 1010 0 1, pc 1011 0 2, pc 1012 0 3, pc 1013 0 3, pc 1014 0 4, pc 1015 0 1, pc 1016 0 2, pc 1017 0 2, pc 1018 0 2, pc 1019 0 2, pc 1020 0 1, pc 1021 0 1, pc 1022 0 1, pc 1023 0 2, pc 1024 0 1, pc 1025 0 1, pc 1026 0 1, pc 1027 0 1, pc 1028 0 3, pc 1029 0 1, pc 1030 0 1, pc 1031 0 2, pc 1032 0 4, pc 1033 0 3, pc 1034 0 2, pc 1035 0 2, pc 1036 0 1, pc 1037 0 3, pc 1038 0 3, pc 1039 0 1, pc 1040 0 2, pc 1041 0 1, pc 1042 0 2, pc 1043 0 2, pc 1044 0 3, pc 1045 0 2, pc 1046 0 2, pc 1047 0 5, pc 1048 0 1, pc 1049 0 2, pc 1050 0 5]

def minpoItemCounts : List ItemCount := [ic 13 0 1 10, ic 37 0 1 6, ic 95 0 1 2, ic 95 0 3 2, ic 98 2 1 2, ic 103 0 1 2, ic 111 0 1 2, ic 117 0 2 3, ic 124 0 2 2, ic 125 0 1 6, ic 137 0 1 3, ic 147 0 1 4, ic 148 0 1 4, ic 149 0 1 2, ic 151 0 1 3, ic 166 0 1 2, ic 168 0 1 2, ic 204 0 1 3, ic 209 0 1 3, ic 233 0 3 3, ic 252 0 2 2, ic 252 0 4 4, ic 258 0 2 2, ic 264 3 2 2, ic 264 10 2 2, ic 306 0 1 5, ic 308 2 1 4, ic 311 0 1 8, ic 325 0 1 3, ic 330 0 1 3, ic 383 0 1 3, ic 384 0 1 4, ic 395 0 1 2, ic 398 3 2 3, ic 398 20 1 4, ic 415 0 2 3, ic 424 2 1 3, ic 424 3 1 2, ic 424 3 2 2, ic 424 5 1 2, ic 424 7 1 2, ic 425 4 1 2, ic 450 0 1 2, ic 460 0 1 3, ic 465 4 1 3, ic 465 4 2 2, ic 465 6 2 4, ic 465 9 1 3, ic 465 10 1 3, ic 469 0 2 2, ic 488 0 4 4, ic 494 0 1 2, ic 497 0 1 4, ic 501 0 3 5, ic 509 0 1 2, ic 512 0 2 2, ic 513 0 1 3, ic 542 0 1 5, ic 542 0 2 2, ic 548 2 1 2, ic 548 4 1 2, ic 563 0 2 4, ic 602 0 1 4, ic 605 4 1 2, ic 607 2 1 2, ic 617 0 1 3, ic 622 2 1 2, ic 624 2 1 2, ic 634 0 1 2, ic 648 0 3 2, ic 651 0 2 2, ic 653 0 1 3, ic 679 0 1 4, ic 682 0 1 4, ic 688 0 1 3, ic 724 0 1 2, ic 725 0 1 3, ic 742 0 1 2, ic 765 0 1 2, ic 766 2 2 2, ic 766 3 1 3, ic 770 0 1 4, ic 775 0 1 4, ic 777 0 1 4, ic 778 0 1 4, ic 786 0 1 3, ic 802 0 1 2, ic 814 0 1 3, ic 817 10 1 2, ic 818 0 3 2, ic 819 0 7 2, ic 824 2 1 3, ic 838 0 1 2, ic 847 0 1 5, ic 851 0 1 4, ic 873 2 1 3, ic 889 0 1 2, ic 891 0 1 5, ic 900 0 1 4, ic 904 3 1 2, ic 921 0 1 3, ic 969 0 1 2, ic 970 0 1 4, ic 974 0 1 3, ic 1028 0 1 2, ic 1029 0 1 2, ic 1037 0 1 2, ic 1042 0 1 2, ic 1046 0 2 3, ic 1047 0 1 3]

def minpoRefs : List Ref := [
  mkRef 508 0 2 524 0 0 0,
  mkRef 515 0 1 349 0 0 0,
  mkRef 847 0 3 384 0 0 1,
  mkRef 848 0 2 330 0 1 0,
]

def minpoDanglingRefs : List Ref := [
]

def minpoRefsOk : Bool := minpoRefs.all (refOkIn minpoArticles minpoParaCounts minpoItemCounts)

theorem minpo_refs_ok : minpoRefsOk = true := by native_decide
theorem minpo_dangling_refs_not_ok : minpoDanglingRefs.all (fun r => !(refOkIn minpoArticles minpoParaCounts minpoItemCounts r)) = true := by native_decide
theorem minpo_refs_count : minpoRefs.length = 4 := by native_decide

-- 外部参照: 商法 (明治三十二年法律第四十八号)
def shohoArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 18 2, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 512 0, aid 513 0, aid 514 0, aid 515 0, aid 516 0, aid 517 0, aid 521 0, aid 522 0, aid 524 0, aid 525 0, aid 526 0, aid 527 0, aid 528 0, aid 529 0, aid 530 0, aid 531 0, aid 532 0, aid 533 0, aid 534 0, aid 535 0, aid 536 0, aid 537 0, aid 538 0, aid 539 0, aid 540 0, aid 541 0, aid 542 0, aid 543 0, aid 544 0, aid 545 0, aid 546 0, aid 547 0, aid 548 0, aid 549 0, aid 550 0, aid 551 0, aid 552 0, aid 553 0, aid 554 0, aid 555 0, aid 556 0, aid 557 0, aid 558 0, aid 559 0, aid 560 0, aid 561 0, aid 562 0, aid 563 0, aid 564 0, aid 565 0, aid 569 0, aid 570 0, aid 571 0, aid 572 0, aid 573 0, aid 574 0, aid 575 0, aid 576 0, aid 577 0, aid 578 0, aid 579 0, aid 580 0, aid 581 0, aid 582 0, aid 583 0, aid 584 0, aid 585 0, aid 586 0, aid 587 0, aid 588 0, aid 589 0, aid 590 0, aid 591 0, aid 592 0, aid 593 0, aid 594 0, aid 595 0, aid 596 0, aid 597 0, aid 598 0, aid 599 0, aid 600 0, aid 601 0, aid 602 0, aid 603 0, aid 604 0, aid 605 0, aid 606 0, aid 607 0, aid 608 0, aid 609 0, aid 610 0, aid 611 0, aid 612 0, aid 613 0, aid 614 0, aid 615 0, aid 616 0, aid 617 0, aid 618 0, aid 684 0, aid 685 0, aid 686 0, aid 687 0, aid 688 0, aid 689 0, aid 690 0, aid 691 0, aid 692 0, aid 693 0, aid 694 0, aid 695 0, aid 696 0, aid 697 0, aid 698 0, aid 699 0, aid 700 0, aid 701 0, aid 702 0, aid 703 0, aid 704 0, aid 705 0, aid 706 0, aid 707 0, aid 708 0, aid 709 0, aid 710 0, aid 711 0, aid 712 0, aid 713 0, aid 714 0, aid 715 0, aid 716 0, aid 737 0, aid 738 0, aid 739 0, aid 740 0, aid 741 0, aid 742 0, aid 743 0, aid 744 0, aid 745 0, aid 746 0, aid 747 0, aid 748 0, aid 749 0, aid 750 0, aid 751 0, aid 752 0, aid 753 0, aid 754 0, aid 755 0, aid 756 0, aid 757 0, aid 758 0, aid 759 0, aid 760 0, aid 761 0, aid 762 0, aid 763 0, aid 764 0, aid 765 0, aid 766 0, aid 767 0, aid 768 0, aid 769 0, aid 770 0, aid 771 0, aid 788 0, aid 789 0, aid 790 0, aid 791 0, aid 792 0, aid 793 0, aid 794 0, aid 795 0, aid 796 0, aid 797 0, aid 798 0, aid 799 0, aid 800 0, aid 801 0, aid 802 0, aid 803 0, aid 804 0, aid 805 0, aid 806 0, aid 807 0, aid 808 0, aid 809 0, aid 810 0, aid 811 0, aid 812 0, aid 813 0, aid 815 0, aid 816 0, aid 817 0, aid 818 0, aid 819 0, aid 820 0, aid 821 0, aid 822 0, aid 823 0, aid 824 0, aid 825 0, aid 826 0, aid 827 0, aid 828 0, aid 829 0, aid 830 0, aid 831 0, aid 842 0, aid 843 0, aid 844 0, aid 845 0, aid 846 0, aid 847 0, aid 848 0, aid 849 0, aid 850 0]

def shohoParaCounts : List ParaCount := [pc 1 0 2, pc 2 0 1, pc 3 0 2, pc 4 0 2, pc 5 0 1, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 2, pc 10 0 1, pc 11 0 2, pc 12 0 2, pc 13 0 1, pc 14 0 1, pc 15 0 2, pc 16 0 3, pc 17 0 4, pc 18 0 2, pc 18 2 3, pc 19 0 4, pc 20 0 1, pc 21 0 3, pc 22 0 1, pc 23 0 2, pc 24 0 1, pc 25 0 2, pc 26 0 1, pc 27 0 1, pc 28 0 2, pc 29 0 1, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 501 0 1, pc 502 0 1, pc 503 0 2, pc 504 0 1, pc 505 0 1, pc 506 0 1, pc 507 0 1, pc 508 0 2, pc 509 0 2, pc 510 0 1, pc 511 0 2, pc 512 0 1, pc 513 0 2, pc 514 0 1, pc 515 0 1, pc 516 0 1, pc 517 0 1, pc 521 0 1, pc 522 0 1, pc 524 0 3, pc 525 0 1, pc 526 0 3, pc 527 0 4, pc 528 0 1, pc 529 0 1, pc 530 0 1, pc 531 0 1, pc 532 0 1, pc 533 0 2, pc 534 0 1, pc 535 0 1, pc 536 0 4, pc 537 0 1, pc 538 0 1, pc 539 0 3, pc 540 0 2, pc 541 0 1, pc 542 0 1, pc 543 0 1, pc 544 0 1, pc 545 0 1, pc 546 0 3, pc 547 0 2, pc 548 0 1, pc 549 0 1, pc 550 0 2, pc 551 0 1, pc 552 0 2, pc 553 0 1, pc 554 0 1, pc 555 0 2, pc 556 0 1, pc 557 0 1, pc 558 0 1, pc 559 0 2, pc 560 0 1, pc 561 0 2, pc 562 0 1, pc 563 0 2, pc 564 0 1, pc 565 0 1, pc 569 0 1, pc 570 0 1, pc 571 0 2, pc 572 0 1, pc 573 0 2, pc 574 0 1, pc 575 0 1, pc 576 0 3, pc 577 0 2, pc 578 0 2, pc 579 0 4, pc 580 0 1, pc 581 0 3, pc 582 0 5, pc 583 0 1, pc 584 0 3, pc 585 0 3, pc 586 0 1, pc 587 0 1, pc 588 0 2, pc 589 0 1, pc 590 0 1, pc 591 0 2, pc 592 0 6, pc 593 0 2, pc 594 0 1, pc 595 0 1, pc 596 0 3, pc 597 0 1, pc 598 0 2, pc 599 0 1, pc 600 0 1, pc 601 0 1, pc 602 0 1, pc 603 0 2, pc 604 0 1, pc 605 0 1, pc 606 0 1, pc 607 0 1, pc 608 0 1, pc 609 0 1, pc 610 0 1, pc 611 0 1, pc 612 0 1, pc 613 0 1, pc 614 0 1, pc 615 0 1, pc 616 0 2, pc 617 0 3, pc 618 0 1, pc 684 0 1, pc 685 0 2, pc 686 0 2, pc 687 0 1, pc 688 0 1, pc 689 0 1, pc 690 0 1, pc 691 0 1, pc 692 0 1, pc 693 0 1, pc 694 0 2, pc 695 0 1, pc 696 0 2, pc 697 0 4, pc 698 0 2, pc 699 0 2, pc 700 0 1, pc 701 0 1, pc 702 0 1, pc 703 0 2, pc 704 0 1, pc 705 0 1, pc 706 0 1, pc 707 0 1, pc 708 0 2, pc 709 0 1, pc 710 0 1, pc 711 0 2, pc 712 0 2, pc 713 0 1, pc 714 0 1, pc 715 0 4, pc 716 0 1, pc 737 0 2, pc 738 0 1, pc 739 0 2, pc 740 0 3, pc 741 0 2, pc 742 0 1, pc 743 0 2, pc 744 0 1, pc 745 0 1, pc 746 0 1, pc 747 0 1, pc 748 0 3, pc 749 0 2, pc 750 0 2, pc 751 0 1, pc 752 0 3, pc 753 0 3, pc 754 0 1, pc 755 0 1, pc 756 0 2, pc 757 0 3, pc 758 0 2, pc 759 0 3, pc 760 0 1, pc 761 0 1, pc 762 0 1, pc 763 0 1, pc 764 0 1, pc 765 0 2, pc 766 0 1, pc 767 0 3, pc 768 0 1, pc 769 0 2, pc 770 0 4, pc 771 0 1, pc 788 0 1, pc 789 0 1, pc 790 0 1, pc 791 0 1, pc 792 0 2, pc 793 0 1, pc 794 0 1, pc 795 0 1, pc 796 0 2, pc 797 0 5, pc 798 0 1, pc 799 0 3, pc 800 0 2, pc 801 0 1, pc 802 0 2, pc 803 0 4, pc 804 0 1, pc 805 0 5, pc 806 0 1, pc 807 0 1, pc 808 0 2, pc 809 0 3, pc 810 0 4, pc 811 0 1, pc 812 0 1, pc 813 0 1, pc 815 0 2, pc 816 0 1, pc 817 0 2, pc 818 0 1, pc 819 0 1, pc 820 0 1, pc 821 0 1, pc 822 0 3, pc 823 0 1, pc 824 0 1, pc 825 0 3, pc 826 0 1, pc 827 0 1, pc 828 0 1, pc 829 0 1, pc 830 0 1, pc 831 0 1, pc 842 0 1, pc 843 0 2, pc 844 0 1, pc 845 0 2, pc 846 0 1, pc 847 0 3, pc 848 0 2, pc 849 0 1, pc 850 0 1]

def shohoItemCounts : List ItemCount := [ic 23 0 1 4, ic 28 0 1 2, ic 501 0 1 4, ic 502 0 1 13, ic 539 0 1 2, ic 541 0 1 3, ic 546 0 1 2, ic 569 0 1 4, ic 571 0 1 5, ic 577 0 2 2, ic 591 0 2 2, ic 601 0 1 7, ic 602 0 1 2, ic 694 0 1 2, ic 698 0 1 5, ic 708 0 1 2, ic 739 0 1 3, ic 741 0 1 2, ic 758 0 1 12, ic 770 0 2 2, ic 801 0 1 2, ic 809 0 1 4, ic 809 0 3 2, ic 810 0 1 4, ic 821 0 1 2, ic 823 0 1 3, ic 826 0 1 5, ic 827 0 1 2, ic 828 0 1 2, ic 842 0 1 5]

def shohoRefs : List Ref := [
  mkRef 817 0 2 817 0 1 0,
]

def shohoDanglingRefs : List Ref := [
]

def shohoRefsOk : Bool := shohoRefs.all (refOkIn shohoArticles shohoParaCounts shohoItemCounts)

theorem shoho_refs_ok : shohoRefsOk = true := by native_decide
theorem shoho_dangling_refs_not_ok : shohoDanglingRefs.all (fun r => !(refOkIn shohoArticles shohoParaCounts shohoItemCounts r)) = true := by native_decide
theorem shoho_refs_count : shohoRefs.length = 1 := by native_decide

