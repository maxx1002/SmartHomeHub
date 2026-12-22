import { ActionDto, RuleAction } from './RuleModels';
import { IdGen } from '../common/IdGen';

export interface SceneDto {
  id: string;
  name: string;
  icon: string;
  accent: string;
  actions: ActionDto[];
  preset: boolean;
}

/**
 * 场景实体：一组设备动作的集合，可一键执行
 */
export class Scene {
  id: string;
  name: string;
  icon: string;
  accent: string;
  actions: RuleAction[] = [];
  preset: boolean = false;

  constructor(name: string, icon: string, accent: string) {
    this.id = IdGen.next('scene');
    this.name = name;
    this.icon = icon;
    this.accent = accent;
  }

  get actionCount(): number {
    return this.actions.length;
  }

  toDto(): SceneDto {
    const actions: ActionDto[] = [];
    for (let i = 0; i < this.actions.length; i++) {
      actions.push(this.actions[i].toDto());
    }
    const dto: SceneDto = {
      id: this.id,
      name: this.name,
      icon: this.icon,
      accent: this.accent,
      actions: actions,
      preset: this.preset
    };
    return dto;
  }

  static fromDto(dto: SceneDto): Scene {
    const scene = new Scene(dto.name, dto.icon, dto.accent);
    scene.id = dto.id;
    scene.preset = dto.preset;
    for (let i = 0; i < dto.actions.length; i++) {
      scene.actions.push(RuleAction.fromDto(dto.actions[i]));
    }
    return scene;
  }
}
