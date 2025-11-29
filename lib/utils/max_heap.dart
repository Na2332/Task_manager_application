class MaxHeap<TaskModel> {
  List<TaskModel> heap = [];
  final int Function(TaskModel a, TaskModel b) compare;

  MaxHeap(this.compare);

  void insert(TaskModel value) {
    heap.add(value);
    _bubbleUp(heap.length - 1);
  }

  TaskModel? extractMax() {
    if (heap.isEmpty) return null;

    TaskModel max = heap.first;
    heap[0] = heap.last;
    heap.removeLast();
    _bubbleDown(0);
    return max;
  }

  void buildHeap(List<TaskModel> elements) {
    heap = elements;
    for (int i = (heap.length ~/ 2) - 1; i >= 0; i--) {
      _bubbleDown(i);
    }
  }

  List<TaskModel> sorted() {
    List<TaskModel> result = [];
    while (heap.isNotEmpty) {
      result.add(extractMax()!);
    }
    return result;
  }

  void _bubbleUp(int index) {
    while (index > 0) {
      int parentIndex = (index - 1) ~/ 2;
      if (compare(heap[index], heap[parentIndex]) > 0) {
        // Swap
        TaskModel temp = heap[index];
        heap[index] = heap[parentIndex];
        heap[parentIndex] = temp;
        index = parentIndex;
      } else {
        break;
      }
    }
  }

  void _bubbleDown(int index) {
    int lastIndex = heap.length - 1;
    while (index <= lastIndex) {
      int leftChildIndex = 2 * index + 1;
      int rightChildIndex = 2 * index + 2;
      int largestIndex = index;

      if (leftChildIndex <= lastIndex &&
          compare(heap[leftChildIndex], heap[largestIndex]) > 0) {
        largestIndex = leftChildIndex;
      }
      if (rightChildIndex <= lastIndex &&
          compare(heap[rightChildIndex], heap[largestIndex]) > 0) {
        largestIndex = rightChildIndex;
      }
      if (largestIndex != index) {
        // Swap
        TaskModel temp = heap[index];
        heap[index] = heap[largestIndex];
        heap[largestIndex] = temp;
        index = largestIndex;
      } else {
        break;
      }
    }
  }
}
