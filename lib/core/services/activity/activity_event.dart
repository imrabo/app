class ActivityEvent {
 final String id,conversationId,requestId,type,title,status; final DateTime createdAt; final Map<String,dynamic> details;
 const ActivityEvent({required this.id,required this.conversationId,required this.requestId,required this.type,required this.title,required this.status,required this.createdAt,required this.details});
 factory ActivityEvent.fromRow(Map<String,dynamic> r)=>ActivityEvent(id:r['id'].toString(),conversationId:r['conversation_id'].toString(),requestId:r['request_id'].toString(),type:r['type'].toString(),title:r['title'].toString(),status:r['status'].toString(),createdAt:DateTime.tryParse(r['created_at'].toString())??DateTime.now(),details:const {});
}