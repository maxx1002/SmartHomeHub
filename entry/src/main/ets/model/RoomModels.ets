/**
 * 房间信息：设备归属房间的注册表
 */
export class RoomInfo {
  id: string;
  name: string;
  icon: string;

  constructor(id: string, name: string, icon: string) {
    this.id = id;
    this.name = name;
    this.icon = icon;
  }
}

export class Rooms {
  static readonly ALL: string = 'all';
  static readonly ALL_NAME: string = '全部设备';

  static readonly LIST: RoomInfo[] = [
    new RoomInfo('living', '客厅', '🛋'),
    new RoomInfo('bedroom', '主卧', '🛏'),
    new RoomInfo('study', '书房', '📚'),
    new RoomInfo('kitchen', '厨房', '🍳'),
    new RoomInfo('balcony', '阳台', '🌿')
  ];

  static nameOf(id: string): string {
    if (id === Rooms.ALL) {
      return Rooms.ALL_NAME;
    }
    for (let i = 0; i < Rooms.LIST.length; i++) {
      if (Rooms.LIST[i].id === id) {
        return Rooms.LIST[i].name;
      }
    }
    return '未分配';
  }

  static iconOf(id: string): string {
    for (let i = 0; i < Rooms.LIST.length; i++) {
      if (Rooms.LIST[i].id === id) {
        return Rooms.LIST[i].icon;
      }
    }
    return '🏠';
  }
}
