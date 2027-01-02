# CODEMAP — INFILTRAITOR

> **GENERATED FILE — do not edit by hand.**
> Produced by `tools/persistent/gen_codemap.py` from the actual GDScript
> source. Regenerate with `python3 tools/persistent/gen_codemap.py`.
> A pre-commit hook blocks commits when this file is stale.
>
> The inviolable rules live in `CLAUDE.md`, their reasons in `docs/technical/RULES_RECORD.md`
> (hand-authored). This file is the mechanical mirror of the code.

**431 scripts · 126547 lines total** (under `godot/scripts/`)

## Index

- **agents/** — actor_pose.gd, agent.gd, guard_attention.gd, guard_enemy.gd, step_pace.gd
- **controllers/** — camera_controller.gd, fow_controller.gd, guard_coordinator.gd, hud_controller.gd, lighting_controller.gd, vision_controller.gd
- **debug/** — actor_viability_bench.gd, dev_vision_status_panel.gd, map_loader_panel.gd, theme_matrix_debug_view.gd, vfx_draw_probe.gd, voxel_ruler_overlay.gd
- **geometry/** — actor_aim_pose3d.gd, actor_breath3d.gd, actor_carry_pose3d.gd, actor_cover_stance3d.gd, actor_gesture3d.gd, actor_head_turn3d.gd, actor_launch_pitch3d.gd, actor_mesh3d.gd, actor_raise_pose3d.gd, actor_recoil3d.gd, actor_turn_stance3d.gd, aim_sequence.gd, board3d_live.gd, board_look.gd, bowl_throw.gd, circle_field3d.gd, cloth_flaps3d.gd, coat_emblem.gd, coat_push3d.gd, control3d.gd, control_scene.gd, cover_hands.gd, cover_shields3d.gd, device_scene.gd, dropped_weapons3d.gd, edge.gd, edge_extractor.gd, edge_registry.gd, face.gd, floor_openings.gd, floor_pile3d.gd, footprint_marks3d.gd, geometry_coords.gd, glass_crack_mirror3d.gd, glass_pane_grouper.gd, glass_voxel_fall3d.gd, grenade_draw.gd, ground_canvas3d.gd, ground_decals3d.gd, ground_grid.gd, ground_scatter.gd, ground_transitions3d.gd, hand_grip.gd, idle_acts.gd, impact_burst3d.gd, junction_resolver.gd, kneel_draw.gd, liquid_falls3d.gd, liquid_flame_tongues.gd, liquid_flames.gd, liquid_sheet3d.gd, lock_scene.gd, mesh_prop_instance.gd, object_mesh3d.gd, pack_draw.gd, particle_math.gd, passage_query.gd, pick_math.gd, pick_scene.gd, press_scene.gd, prop_block.gd, prop_fragment_sim.gd, prop_fragments3d.gd, prop_mesh3d.gd, prop_model_fit.gd, prop_shadow.gd, prop_voxelizer.gd, quad_field3d.gd, search_scene.gd, shard_field3d.gd, shell_casings3d.gd, shot_projectiles3d.gd, slab.gd, slab_generator.gd, slab_registry.gd, slice.gd, slice_generator.gd, small_thing3d.gd, soft_sheet3d.gd, soft_sheet_group.gd, soft_sheet_rest_cache.gd, soft_sheet_sim.gd, swing_trail3d.gd, tie_scene.gd, tripo_figure.gd, tripo_pose_kit.gd, tripo_wall_lean.gd, vision_cone3d.gd, voxel.gd, voxel_board.gd, voxel_container.gd, wall_button3d.gd, wall_visit.gd, world_canvas3d.gd
- **navigation/** — guard_pathfinder.gd, movement_overlay.gd, path_preview.gd
- **overlays/** — aim_bubble_overlay.gd, blast_wireframe_overlay.gd, ceiling_prop_overlay.gd, debris_overlay.gd, elite_exposure_overlay.gd, ember_overlay.gd, explosion_flash_overlay.gd, exposure_overlay.gd, floating_collectible.gd, glass_rain_overlay.gd, grenade_prop.gd, gu_grid_overlay.gd, height_overlay.gd, layout_overlay3d.gd, light_overlay.gd, light_ray_overlay.gd, noise_overlay.gd, occlusion_overlay.gd, shadow_boundary_overlay.gd, shadow_overlay.gd, shrapnel_overlay.gd, smoke_spark_overlay.gd, target_cursor_overlay.gd, temporal_overlay.gd, throw_arc_overlay.gd, throw_perimeter_overlay.gd, tile_overlay.gd, tile_risk_overlay.gd, tracer_overlay.gd, trail_overlay.gd, vent_emitter.gd
- **systems/** — board_probe.gd, capture_framer.gd, capture_profiles.gd, cell_plane_store.gd, cosmetic_density.gd, attachment_def.gd, attachment_registry.gd, blast_calculator.gd, bomb_def.gd, bomb_registry.gd, detonation_entry_writer.gd, detonation_plan_builder.gd, detonation_presenter.gd, glass_crack.gd, glass_crack_params.gd, glass_fall.gd, glass_opening.gd, glass_shard_shapes.gd, glass_shatter.gd, glass_support.gd, material_resistance_table.gd, pane_frame.gd, rubble_presets.gd, shot_hit_roll.gd, shot_punch_table.gd, soft_sheet_presets.gd, structural_support.gd, voxel_weakness.gd, weapon_def.gd, weapon_registry.gd, dev_flag.gd, dev_flags.gd, earth_variant_selector.gd, enemy_phase_controller.gd, facade_sampler.gd, fluid_container.gd, fluid_plane.gd, frame_rate.gd, frame_split.gd, gfx_census.gd, glass_materials.gd, grenade_roll.gd, image_source.gd, json_file.gd, exposure_system.gd, light_anchor.gd, light_registry.gd, light_source.gd, shadow_projector.gd, shadow_result.gd, voxel_light_field.gd, liquid_agent_status.gd, liquid_corrosion.gd, liquid_exposure.gd, liquid_field.gd, liquid_fire.gd, liquid_fire_lights.gd, liquid_glow.gd, liquid_registry.gd, liquid_surface_state.gd, localization_manager.gd, material_registry.gd, material_rows.gd, mem_stage.gd, metal_pattern.gd, model_paths.gd, noise_system.gd, occlusion_set.gd, paint_palette.gd, claim_grid.gd, detonation_prediction.gd, prediction_cache.gd, prediction_reaper.gd, walk_warmer.gd, world_delta.gd, prop_def.gd, prop_registry.gd, prop_validator.gd, prop_vox_library.gd, registries_autoload.gd, save_state.gd, scenario_draw.gd, scenario_runner.gd, secondary_tables.gd, slot_def.gd, stone_pattern.gd, surface_rules.gd, telemetry.gd, texture_resolver.gd, tic_system.gd, turn_manager.gd, version_info.gd, view_context.gd, vox_model.gd, vox_prop_builder.gd, voxel_fire.gd, voxel_store.gd, wood_pattern.gd, world_render_scale.gd
- **tools/** — actor_decisions_selftest.gd, agent_menu_selftest.gd, as_he_is_selftest.gd, blast_calculator_selftest.gd, blast_purity_selftest.gd, board_look_selftest.gd, board_probe_selftest.gd, capture_framer_selftest.gd, carry_pose.gd, circle_field_octagon_selftest.gd, cloth_flaps_selftest.gd, coat_push_selftest.gd, control_scene_selftest.gd, cosmetic_density_selftest.gd, cover_hands_selftest.gd, cover_long_selftest.gd, cover_query_selftest.gd, cover_run_selftest.gd, cover_stance_selftest.gd, creep_gait.gd, creep_selftest.gd, detonation_plan_selftest.gd, dev_flags_selftest.gd, device_scene_selftest.gd, dropped_weapons_selftest.gd, dump_glass_openings.gd, earth_variant_selftest.gd, fixed_floor_selftest.gd, floor_integration_selftest.gd, floor_openings_selftest.gd, floor_pile_tiles_selftest.gd, floor_zone_bake_selftest.gd, fluid_container_selftest.gd, fluid_plane_selftest.gd, geometry_selftest.gd, glass_crack_selftest.gd, glass_fall_selftest.gd, glass_shard_shapes_capture.gd, glass_shard_shapes_selftest.gd, glass_shatter_selftest.gd, glass_transparency_selftest.gd, grenade_roll_selftest.gd, ground_canvas3d_selftest.gd, ground_decals_selftest.gd, ground_grid_selftest.gd, ground_scatter_selftest.gd, half_thickness_selftest.gd, hud_seam_selftest.gd, idle_acts_selftest.gd, input_controller_selftest.gd, iso_projection_selftest.gd, liquid_fire_selftest.gd, liquid_guards_selftest.gd, liquid_registry_selftest.gd, liquid_rules_selftest.gd, liquid_status_selftest.gd, liquid_test_world.gd, lock_scene_selftest.gd, map_layout_selftest.gd, map_lint.gd, mapfile_roundtrip_selftest.gd, material_reform_selftest.gd, material_rows_selftest.gd, material_tints_selftest.gd, material_tree_selftest.gd, negative_storey_selftest.gd, neon_flicker_selftest.gd, occlusion_set_selftest.gd, occlusion_view_selftest.gd, paint_palette_selftest.gd, pane_frame_selftest.gd, panel_base_selftest.gd, particle_space_selftest.gd, passage_query_selftest.gd, pick_scene_selftest.gd, press_scene_selftest.gd, project_lint_validator.gd, prop_01_selftest.gd, prop_fragment_sim_selftest.gd, prop_model_path_selftest.gd, prop_shadow_selftest.gd, prop_slot_selftest.gd, prop_voxelizer_selftest.gd, registry_load_errors_selftest.gd, resolver_hardening_selftest.gd, roof_bake_selftest.gd, roof_entity_selftest.gd, roof_integration_selftest.gd, roof_light_selftest.gd, roof_occlusion_selftest.gd, roof_sheet_release_selftest.gd, roof_slab_selftest.gd, save_state_file_selftest.gd, save_state_selftest.gd, scenario_draw_selftest.gd, scenario_selftest.gd, search_scene_selftest.gd, shot_projectiles_selftest.gd, slab_geometry_selftest.gd, slab_render_selftest.gd, slice_geometry_selftest.gd, sneak_gait.gd, soft_sheet_sim_selftest.gd, soot_stamp_selftest.gd, soot_truth_selftest.gd, stealth_core_selftest.gd, step_turn.gd, strike_selftest.gd, structural_support_selftest.gd, surface_rules_selftest.gd, telemetry_selftest.gd, texture_resolver_selftest.gd, tie_scene_selftest.gd, tripo_figure_selftest.gd, tripo_game_clips.gd, tripo_pose_dump.gd, turn_stance_selftest.gd, vent_emitter_selftest.gd, version_info_selftest.gd, vox_model_selftest.gd, voxel_decal_selftest.gd, voxel_fire_selftest.gd, voxel_handle_selftest.gd, voxel_light_incremental_selftest.gd, voxel_persist_selftest.gd, voxel_store_selftest.gd, wall_pose.gd, wall_visit_selftest.gd, weapon_low_selftest.gd
- **ui/** — controls_panel.gd, detonate_context_menu.gd, enemy_banner_panel.gd, event_card.gd, fog_of_war_overlay.gd, main_menu_panel.gd, modal_stack.gd, options_panel.gd, panel_base.gd, selection_overlay.gd, showcase_panel.gd, tile_labels_overlay.gd, top_bar_panel.gd, window_base.gd
- **world/** — room_builder.gd, agent_cover_controller.gd, agent_menu_controller.gd, agent_shot_controller.gd, as_he_is.gd, body_search.gd, capture_controller.gd, chokehold.gd, control_use.gd, debug_tools_controller.gd, device_use.gd, grenade_controller.gd, input_controller.gd, liquid_rules_controller.gd, lock_use.gd, pick_up.gd, scenario_steps.gd, selection_controller.gd, shot_resolver.gd, turn_controller.gd, wall_press.gd, world_markers_overlay_controller.gd, zip_ties.gd, cover_query.gd, level_graph.gd, playground_map.gd, procedural_map.gd, sigma_01_map.gd, file_map_source.gd, map_catalog.gd, map_compass.gd, map_compiler.gd, map_envelope.gd, map_geometry.gd, map_layout.gd, map_file_service.gd, map_section_registry.gd, map_sections_v1.gd, roof_sheet_release.gd, room.gd, tile_semantics.gd, iso_projection.gd, perspective_mapper.gd, wall_edge_data.gd

---

## agents/

### `actor_pose.gd`

`class_name ActorPose` · extends `Node` · 486 lines

`godot/scripts/agents/actor_pose.gd`

> ActorPose — WHAT an actor's figure is doing: its facing, posture, grip, weapon, walk, throw and head. It draws nothing; `ActorMesh3D` draws it (RENDER3D R3D-ACTORS, `ACTOR` D64). R3D-ACTORS step 5 (2026-10-01) RETIRED THE GAMEPLAY FRAME BAKE from this node: the colour/normal frame sets, the head and hat layers, the per-posture anchors and D17's normal-map relight are gone, and with them every texture this file loaded (D42's RAM was the atlases'). What stayed is the half both renderers shared, unchanged in meaning: - FACING, SNAPPED AT THE GU BOUNDARY (D47), one of FOUR (D44, kept for gameplay at step 2: the mesh could turn to any yaw, but whether movement keeps four facings is a design question, and keeping it changes nothing). Stored as the BASE grid step it came from, so it survives a camera turn by construction. - THE POSTURE, THE GRIP, THE WEAPON. Each is now a name the live rig has an action for (`tools/asset_generation/r3d_live_rig_export.py`); a name it does not have is refused loudly and the previous one kept. - THE WALK, read straight off the step's progress (one cycle per GU, D61): no accumulator to drift. Standing only, as before: a crouched or prone figure slides. - THE THROW: raise (held for the aim), release, and the cancel as the raise played backwards (the Director's own reuse rule). `throw_released` fires when the release crosses THROW_RELEASE_FRACTION — the fraction of the key list p3_throw_export.py releases at — and at the latest when the release ends, because `execute_grenade_throw()` awaits it. Standing only, as the bake was. - THE HEAD'S GRID ANGLE (a guard looking where its cone points), clamped to HEAD_YAW_LIMIT_DEG off the body by the mesh. It was `AgentSprite`, a `Sprite2D` that drew nothing; it is a plain `Node` now (RETIRE of R3D-RETIRE-2D). The members that hold it are `Agent.pose` / `attach_pose()` (renamed from `sprite` / `attach_sprite()` on 2026-11-11, HERITAGE T1).

**Signals**
- `signal throw_released`

**Constants / tuning**
- `THROW_RAISE` = `"raise"`
- `THROW_RELEASE` = `"release"`
- `THROW_RELEASE_FRACTION` = `0.5`
- `HEAD_YAW_LIMIT_DEG` = `60.0`
- `POSTURES` = `["standing", "crouch", "prone"]`
- `GRIPS` = `["", "_aimed"]`
- `HELD` = `["shotgun", "pistol"]`
- `STEPS` = `[Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]`
- `START_STEP` = `Vector2i(0, -1)`
- `SHOT_STANCES` = `["hip", "aimed"]`

**Public vars**
- `var steps_round: bool = false`
- `var throw_aim_dir: Vector2 = Vector2.ZERO`
- `var throws_from_cover: bool = false`
- `var throws_low: bool = false`
- `var turn_aim_dir: Vector2 = Vector2.ZERO`
- `var turn_clip: String = ""`
- `var turn_t: float = 0.0`
- `var turn_step: Vector2i = Vector2i.ZERO`
- `var shot_aim_dir: Vector2 = Vector2.ZERO`
- `var launch_elevation: float = NAN`
- `var frame_family: String = ""`
- `var grip: String = ""`
- `var weapon: String = "shotgun"`
- `var weapon_id: String = ""`
- `var carry: bool = false`
- `var alert: bool = false`
- `var lean_step: Vector2i = Vector2i.ZERO`
- `var lean_side: bool = false`
- `var cover_step: Vector2i = Vector2i.ZERO`
- `var cover_end: Vector2i = Vector2i.ZERO`
- `var cover_out: bool = false`
- `var cover_looks: bool = false`
- `var cover_throw: bool = false`
- `var cover_low: bool = false`
- `var cover_knee: bool = false`
- `var cover_face: float = 0.375`
- `var cover_past: float = 0.0`
- `var cover_top: float = 0.5`
- `var cover_home: Vector2 = Vector2.INF`
- `var under_way: bool = false`
- `var muzzle_attachment: String = ""`
- `var shot_stance: String = "hip"`
- `var stow_weapon: bool = false`
- `var grip_moves: bool = false`
- `var weapon_low: bool = false`
- `var room: Node = null`
- `var one_shot: String = ""`
- `var gesturing: bool = false`
- `var stays_low: bool = false`
- `var one_shot_t: float = 0.0`
- `var one_shot_held: bool = false`
- `var one_shot_armed: bool = false`
- `var one_shot_brace: bool = false`
- `var one_shot_special: bool = false`
- `var one_shot_turned: bool = false`
- `var one_shot_waits: float = 0.0`
- `var one_shot_shift: Vector3 = Vector3.ZERO`
- `var impact_kind: String = ImpactBurst3D.COMMON`
- `var impact_t: float = -1.0`
- `var impact_bone: String = "Head"`
- `var stealth: bool = false`
- `var creeping: bool = false`
- `var dress: String = TripoFigure.OWN_DRESS`
- `var passages: Dictionary = {}`
- `var dash_rate: float = 0.0`
- `var dash_len: float = 0.0`
- `var stop_side: String = ""`
- `var stop_t: float = -1.0`

**Public API**
- `func setup(p_room: Node) -> bool:`
- `func face_step(step: Vector2i) -> void:`
- `func turned_to(step: Vector2i) -> void:`
- `func wants_the_body() -> bool:`
- `func facing_step() -> Vector2i:`
- `func quarters_to(step: Vector2i) -> int:`
- `func face_direction(dir: Vector2i) -> void:`
- `func play_one_shot(id: String, held: bool, armed: bool = false) -> void:`
- `func is_crouched() -> bool:`
- `func kneels_at_cover() -> bool:`
- `func is_standing() -> bool:`
- `func set_posture_name(id: String) -> void:`
- `func set_grip(id: String) -> void:`
- `func set_shot_stance(stance: String) -> bool:`
- `func preload_grip(id: String) -> bool:`
- `func set_weapon(id: String) -> bool:`
- `func set_walk_phase_quantise(_n: int) -> void:`
- `func set_walk_phase(progress01: float) -> void:`
- `func stop_walking() -> void:`
- `func set_dash(on: bool) -> void:`
- `func gait() -> String:`
- `func set_head_yaw_grid_deg(grid_deg: float) -> void:`
- `func set_dev_vision(enabled: bool) -> void:`
- `func update_for_cell() -> void:`
- `func figure() -> ActorMesh3D:`
- `func head_offset_px() -> Vector2:`
- `func play_throw(sequence: String, seconds: float, hold: bool = false, reversed_playback: bool = false) -> bool:`
- `func is_throwing() -> bool:`
- `func stop_throw() -> void:`
- `func mesh_state() -> Dictionary:`

---

### `agent.gd`

`class_name Agent` · extends `Node2D` · 821 lines

`godot/scripts/agents/agent.gd`

**Signals**
- `signal move_started(from_cell: Vector2i, to_cell: Vector2i)`
- `signal step_finished(cell: Vector2i)`
- `signal move_finished(cell: Vector2i)`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `POSTURE_CHANGE_AP` = `1`
- `POSTURE_DETECTION_MULT` = `{ Posture.STANDING:  1.00, Posture.CROUCHING: 0.55, Posture.PRONE:     0.20, }`
- `POSTURE_MOVE_AP_COST` = `{ Posture.STANDING:  0, Posture.CROUCHING: 1,   ## each tile costs +1 extra AP Posture.PRONE:     99,  ## cannot move (99 = effective block) }`
- `POSTURE_HIT_MULT` = `{ Posture.STANDING:  1.00, Posture.CROUCHING: 0.50, Posture.PRONE:     0.70, }`
- `POSTURE_AIM_MULT` = `{ Posture.STANDING:  1.00, Posture.CROUCHING: 0.75, Posture.PRONE:     0.50, }`
- `DRESSES` = `{TripoFigure.OWN_DRESS: {"sneaks": false}, "black": {"sneaks": true}}`
- `POSTURE_SPRITE_NAME` = `{ Posture.STANDING: "standing", Posture.CROUCHING: "crouch", Posture.PRONE: "prone", }`
- `COVER_FULL_MULT` = `0.20`
- `COVER_PARTIAL_MULT` = `0.55`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `HEAD_OFFSET` = `{ Posture.STANDING: Vector2(0.0, -64.0), Posture.CROUCHING: Vector2(0.0, -44.0), Posture.PRONE: Vector2(26.0, -10.0), }`
- `MUZZLE_DROP_FRACTION` = `0.18`
- `THROW_RAISE_SECONDS` = `0.18`
- `THROW_RELEASE_SECONDS` = `0.40`
- `THROW_CANCEL_SECONDS` = `0.12`
- `COVER_WAIT_MAX_S` = `3.0`
- `STOW_WAIT_MAX_S` = `2.0`
- `COVER_RING_RADIUS_PX` = `30.0`
- `COVER_RING_SEGMENTS` = `32`

**Public vars**
- `var posture: Posture = Posture.STANDING`
- `var dress: String = TripoFigure.OWN_DRESS`
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var cell: Vector2i = Vector2i.ZERO`
- `var vision_radius: int = 7`
- `var is_moving: bool = false`
- `var dev_vision: bool = false`
- `var pose: ActorPose = null`
- `var cover_state: CoverType = CoverType.NONE`
- `var cover_direction: Vector2i = Vector2i.ZERO`
- `var step_duration: float = 0.56`
- `var turn_rate: float = 1.5`

**Public API**
- `func throw_origin() -> Vector2:`
- `func head_point() -> Vector2:`
- `func muzzle_points() -> Dictionary:`
- `func grenade_release_points() -> Dictionary:`
- `func play_shot_kick() -> bool:`
- `func set_shot_stance(stance: String) -> bool:`
- `func weapon_at_stance() -> bool:`
- `func facing_aim() -> bool:`
- `func figure_name() -> String:`
- `func arms_ready() -> bool:`
- `func weapon_out() -> bool:`
- `func fire_projectile(to: Vector3, normal: Vector3, host: Vector3i) -> bool:`
- `func muzzle_origin() -> Vector2:`
- `func grenade_in_hand() -> bool:`
- `func play_throw_raise() -> bool:`
- `func play_throw_cancel() -> bool:`
- `func play_throw_release() -> bool:`
- `func set_grip(grip: String) -> void:`
- `func throw_launch_height() -> float:`
- `func setup(offset: Vector2, start_cell: Vector2i) -> void:`
- `func attach_pose(p_room: Node) -> bool:`
- `func set_cell(new_cell: Vector2i) -> void:`
- `func get_vision_radius() -> int:`
- `func set_posture(new_posture: Posture) -> void:`
- `func set_dress(id: String) -> void:`
- `func next_dress() -> String:`
- `func sneaks(fighting: bool) -> bool:`
- `func set_dev_vision(enabled: bool) -> void:`
- `func on_perspective_changed() -> void:`
- `func update_cover(blocked_cells: Dictionary) -> void:`
- `func move_along_path(path: Array[Vector2i], dash: bool = false, in_hand: bool = false, fighting: bool = false, by_cover: bool = false) -> void:`
- `func turn_to(step: Vector2i, setting_off: bool = false) -> void:`
- `func take_cover(step: Vector2i, end: Vector2i, out: bool, low: bool = false, face: float = 0.375, knee: bool = false, top: float = 0.5, past: float = 0.0, throws: bool = false, looks: bool = false) -> bool:`
- `func leave_cover() -> void:`
- `func arriving() -> bool:`
- `func turn_toward(dir: Vector2i) -> void:`
- `func faces() -> Vector2i:`
- `func frame_seconds() -> float:`
- `func set_board3d(board: Node3D) -> void:`

---

### `guard_attention.gd`

`class_name GuardAttention` · extends `RefCounted` · 21 lines

`godot/scripts/agents/guard_attention.gd`

**Constants / tuning**
- `DECAY_RATE` = `0.65`

**Public vars**
- `var target_cell: Vector2i = Vector2i.ZERO`
- `var interest: float = 0.0`
- `var timer: float = 0.0`

**Public API**
- `func focus(p_cell: Vector2i, strength: float, duration: float) -> void:`
- `func update(delta: float) -> void:`
- `func active() -> bool:`

---

### `guard_enemy.gd`

`class_name GuardEnemy` · extends `Node2D` · 1550 lines

`godot/scripts/agents/guard_enemy.gd`

**Signals**
- `signal move_started(from_cell: Vector2i, to_cell: Vector2i)`
- `signal step_finished(cell: Vector2i)`
- `signal move_finished(cell: Vector2i)`
- `signal whistled(origin_cell: Vector2i, last_known: Vector2i)`
- `signal radioed(origin_cell: Vector2i, last_known: Vector2i)`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TileOverlayClass` = `preload("res://godot/scripts/overlays/tile_overlay.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `STEP_DURATION_BASE` = `0.13`
- `PATROL_STEP_S` = `0.56`
- `FOV_DISTANCE_CURVE` = `[ 1.00, 1.00, 0.95, 0.88, 0.70, 0.48, 0.20, 0.06, 0.01 ]`
- `FOV_LATERAL_FALLOFF` = `[1.0, 0.50, 0.10]`
- `VISION_RANGE` = `6`
- `CONE_RANGE` = `7`
- `RELAXED_REACH` = `0.4`
- `STATE_PATROL` = `"patrol"`
- `STATE_SUSPICIOUS` = `"suspicious"`
- `STATE_ALERT` = `"alert"`
- `STATE_CHASE` = `"chase"`
- `STATE_SEARCH` = `"search"`
- `INVALID_CELL` = `Vector2i(-9999, -9999)`
- `SHADOW_MULT` = `0.30`
- `PENUMBRA_MULT` = `0.55`
- `TIMER_ALERT_TO_CHASE` = `3`
- `TIMER_SUSPICIOUS_TO_PATROL` = `4`
- `TIMER_CHASE_TO_SEARCH` = `3`
- `TIMER_SEARCH_TO_SUSPICIOUS` = `2`
- `TIMER_NOISE_SUSPICIOUS` = `3`
- `TIMER_NOISE_SUSPICIOUS_MED` = `2`
- `CONE_REDRAW_ANGLE_DEG` = `1.0`
- `TURN_SPEED` = `4.0`
- `LOOK_REACH_DEG` = `Vector2(30.0, 60.0)`
- `LOOK_STAY_S` = `Vector2(0.5, 1.3)`
- `LOOK_RAD_S` = `1.7`
- `LEAN_CARD` = `"lean"`
- `SEARCH_RADIUS` = `2`
- `SEARCH_TURNS_MAX` = `5`
- `COMMS_LABEL_DURATION` = `2.0`
- `PATROL_DASH_PX` = `8.0`
- `MUZZLE_FALLBACK_PX` = `48.0`
- `DETECTION_LABEL_HEIGHT_PX` = `82.0`

**Public vars**
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var enemy_id: String = ""`
- `var faction: StringName = &"agency"`
- `var body: String = ""`
- `var weapon: String = ""`
- `var aim_cell: Vector2i = INVALID_CELL`
- `var knocked_out: bool = false:`
- `var killed: bool = false`
- `var tied: bool = false`
- `var heavy: bool = false`
- `var disarmed: bool = false:`
- `var cell: Vector2i = Vector2i.ZERO`
- `var patrol_route: Array[Vector2i] = []`
- `var patrol_index: int = 0`
- `var facing: Vector2i = Vector2i.UP`
- `var pose: ActorPose = null`
- `var state: String = STATE_PATROL`
- `var state_timer: int = 0`
- `var last_known_agent_cell: Vector2i = INVALID_CELL`
- `var is_moving: bool = false`
- `var fov_degrees: float = 90.0`
- `var fov_range: int = 8`
- `var facing_angle_deg: float = 0.0`
- `var body_angle: float   = 0.0`
- `var vision_angle: float = 0.0`
- `var lean_step: Vector2i = Vector2i.ZERO`
- `var lean_side: bool = false`
- `var LEAN_DECK: PackedStringArray = [LEAN_CARD, "stand", "stand_2", "stand_3"]`
- `var LEAN_TURNS := Vector2i(2, 3)`
- `var LEAN_REACH: float = 0.25`
- `var LEAN_FOV_DEG: float = 60.0`
- `var LEAN_NOTICE: float = 0.5`
- `var attention: GuardAttention = GuardAttention.new()`
- `var dev_vision: bool = false`
- `var detection: float = 0.0`
- `var idle_turns_remaining: int = 0`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func set_los_data(blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i = Vector2i.ZERO, shadow_tiles: Dictionary = {}) -> void:`
- `func setup( offset: Vector2, id: String, route: Array[Vector2i], start_index: int = 0 ) -> void:`
- `func reset_to_route_start() -> void:`
- `func detection_range() -> int:`
- `func sight_angle_deg() -> float:`
- `func sight_fov_deg() -> float:`
- `func unaware_of(at: Vector2i) -> bool:`
- `func is_leaning() -> bool:`
- `func settle(walls: Array[Vector2i], taken: Callable) -> void:`
- `func lean_on(walls: Array[Vector2i], taken: Callable, turns: int) -> void:`
- `func leave_wall(as_he_faces: bool) -> void:`
- `func evaluate_detection( player_cell: Vector2i, _vision_range: int = VISION_RANGE, blocked_cells: Dictionary = {}, blocked_edges: Dictionary = {}, _close_warning_range: int = 2, agent_ref: Agent = null ) -> Dictionary:`
- `func pick_next_patrol_cell( occupied_cells: Dictionary, blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i ) -> Vector2i:`
- `func move_to_cell_animated( new_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i ) -> void:`
- `func move_along_path(path: Array[Vector2i]) -> void:`
- `func can_see_cell(target_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary) -> bool:`
- `func receive_alert(known_cell: Vector2i, target_state: String) -> void:`
- `func observe_player(player_visible: bool, severity: int, player_cell: Vector2i) -> void:`
- `func has_pistol() -> bool:`
- `func ready_weapon(stance: String) -> void:`
- `func end_shot() -> void:`
- `func muzzle_points() -> Dictionary:`
- `func muzzle_origin() -> Vector2:`
- `func play_shot_kick() -> bool:`
- `func weapon_up() -> bool:`
- `func hear_noise(noise_tile: Vector2i, perceived_intensity: float) -> void:`
- `func tick_state() -> void:`
- `func choose_next_cell( occupied_cells: Dictionary, blocked_cells: Dictionary, blocked_edges: Dictionary, player_cell: Vector2i, room_size: Vector2i ) -> Vector2i:`
- `func clear_to(from: Vector2, angle: float) -> float:`
- `func beam_size(on_the_floor: bool) -> Vector2:`
- `func attach_pose(p_room: Node) -> bool:`
- `func set_board3d(board: Node3D) -> void:`

---

### `step_pace.gd`

`class_name StepPace` · extends `RefCounted` · 86 lines

`godot/scripts/agents/step_pace.gd`

> StepPace — how an actor covers one GU of a move, second by second: the authored START of its gait on the move's first cell (`ActorPose.passages`; from the crouch, the rise), its authored STOP on the last, an even pace in between. One for the Agent and the guards (2026-12-23: until then a guard set off and halted in one frame). The passages are ground covered per frame with the planted foot still, so the actor follows them instead of a constant speed; each is played at the rate that makes it meet the move's own pace. A move of one cell may hold both. What does not fit is left out, and `ActorMesh3D` eases the cut.

**Public vars**
- `var seconds: float = 0.0`

**Public API**
- `func ground_at(t: float) -> float:`
- `func stop_at(t: float) -> float:`

---

## controllers/

### `camera_controller.gd`

extends `Node` · 290 lines

`godot/scripts/controllers/camera_controller.gd`

**Constants / tuning**
- `DRAG_THRESHOLD_SQ` = `64.0`
- `ZOOM_MIN` = `0.20`
- `ZOOM_MAX` = `1.20`
- `ZOOM_STEP` = `0.06`
- `CAMERA_MAX_BORDER_TILES` = `4`
- `CAMERA_SOFT_ZONE_TILES` = `2`
- `WORLD_TILE_PX` = `128.0`

**Public vars**
- `var capture_locked: bool = false`
- `var capture_shake: bool = true`
- `var shake_phase: float = 0.0`
- `var shake_frequency_x: float = 31.0`
- `var shake_frequency_y: float = 23.0`
- `var shake_decay_power: float = 2.0`

**Public API**
- `func capture_refuses(who: String) -> bool:`
- `func setup(camera_ref: Camera2D, room_ref: Node2D) -> void:`
- `func handle_input(event: InputEvent) -> bool:`
- `func glide_to(point: Vector2, seconds: float) -> void:`
- `func focus_on(world_pos: Vector2) -> void:`
- `func shake(duration: float, amplitude: float) -> void:`
- `func stop_shake() -> void:`
- `func set_zoom_for_capture(new_z: float) -> void:`

---

### `fow_controller.gd`

extends `Node` · 77 lines

`godot/scripts/controllers/fow_controller.gd`

**Public API**
- `func setup(room_ref: Node2D, fog_of_war_ref: FogOfWarOverlay, fog_rect_ref: ColorRect) -> void:`
- `func initialize_fog(visual_offset: Vector2, room_size: Vector2i) -> void:`
- `func reveal_around(center: Vector2i, radius: int) -> void:`
- `func reset_fog() -> void:`
- `func add_peek_reveal(cell: Vector2i) -> void:`
- `func reset_peek_reveals() -> void:`
- `func is_cell_revealed(cell: Vector2i) -> bool:`
- `func update_vision_center(_agent_world_pos: Vector2, agent_screen_uv: Vector2, vision_radius_tiles: float, zoom: float, vp_size: Vector2) -> void:`

---

### `guard_coordinator.gd`

extends `Node` · 96 lines

`godot/scripts/controllers/guard_coordinator.gd`

**Public API**
- `func setup(room_ref: Node2D) -> void:`
- `func register_guard(guard: Object) -> void:`

---

### `hud_controller.gd`

extends `Node` · 341 lines

`godot/scripts/controllers/hud_controller.gd`

**Signals**
- `signal end_turn_requested()`
- `signal reset_requested()`
- `signal fullscreen_toggled(enabled: bool)`
- `signal viewport_toggled()`
- `signal numbers_toggled(enabled: bool)`
- `signal perspective_requested(direction: String)`
- `signal view_mode_toggled(which: String, is_pressed: bool)`
- `signal event_card_covers()`
- `signal event_card_closed()`

**Constants / tuning**
- `EventCardRef` = `preload("res://godot/scripts/ui/event_card.gd")`
- `_ACTIVE_MOD` = `Color(1.0, 1.0, 1.0, 1.0)`
- `_INACTIVE_MOD` = `Color(1.0, 1.0, 1.0, 0.45)`
- `_DIM_MOD` = `Color(1.0, 1.0, 1.0, 0.35)`

**Public API**
- `func setup(hud_root: Node) -> void:`
- `func update_ap(current: int, max_ap: int, is_enemy_phase: bool = false) -> void:`
- `func update_alert(pct: float) -> void:`
- `func show_enemy_banner() -> void:`
- `func hide_enemy_banner() -> void:`
- `func show_busted(text_key: String = "ui.banner.busted") -> void:`
- `func hide_busted() -> void:`
- `func show_event_card(kind: String, title: String, lines: Array[String], picture: String, from: Vector2, backwards: bool = false) -> bool:`
- `func skip_event_card() -> void:`
- `func is_auto_end_turn_enabled() -> bool:`
- `func set_numbers_button_active(active: bool) -> void:`
- `func set_viewport_button_text(text: String) -> void:`
- `func set_perspective_active(direction: String) -> void:`
- `func set_view_mode_active(which: String, enabled: bool) -> void:`
- `func set_capture_hidden(hidden: bool) -> void:`
- `func is_capture_hidden() -> bool:`
- `func board_rect() -> Rect2:`
- `func set_perspective_pad_visible(is_visible: bool) -> void:`
- `func add_toolbar_button(button: Button) -> bool:`

---

### `lighting_controller.gd`

extends `Node` · 294 lines

`godot/scripts/controllers/lighting_controller.gd`

**Signals**
- `signal lighting_rebuilt()`

**Constants / tuning**
- `LightRegistryClass` = `preload("res://godot/scripts/systems/lighting/light_registry.gd")`
- `ShadowProjectorClass` = `preload("res://godot/scripts/systems/lighting/shadow_projector.gd")`
- `ExposureSystemClass` = `preload("res://godot/scripts/systems/lighting/exposure_system.gd")`
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`
- `LightAnchorClass` = `preload("res://godot/scripts/systems/lighting/light_anchor.gd")`
- `TileSemanticsClass` = `preload("res://godot/scripts/world/tile_semantics.gd")`

**Public API**
- `func setup(room_ref: Node2D) -> void:`
- `func get_light_registry():`
- `func get_exposure_system():`
- `func get_tile_semantics_map() -> Dictionary:`
- `func get_light_anchors() -> Array:`
- `func get_shadow_results() -> Array:`
- `func add_extra_lights(lights: Array) -> void:`
- `func clear_extra_lights() -> void:`
- `func rebuild_tactical() -> void:`
- `func rebuild() -> void:`
- `func rebuild_all() -> void:`

---

### `vision_controller.gd`

extends `Node2D` · 325 lines

`godot/scripts/controllers/vision_controller.gd`

**Constants / tuning**
- `LightOverlayClass` = `preload("res://godot/scripts/overlays/light_overlay.gd")`
- `ShadowOverlayClass` = `preload("res://godot/scripts/overlays/shadow_overlay.gd")`
- `ExposureOverlayClass` = `preload("res://godot/scripts/overlays/exposure_overlay.gd")`
- `TileRiskOverlayClass` = `preload("res://godot/scripts/overlays/tile_risk_overlay.gd")`
- `HeightOverlayClass` = `preload("res://godot/scripts/overlays/height_overlay.gd")`
- `TemporalOverlayClass` = `preload("res://godot/scripts/overlays/temporal_overlay.gd")`
- `EliteExposureOverlayClass` = `preload("res://godot/scripts/overlays/elite_exposure_overlay.gd")`
- `HEAT_OVERLAY_Z` = `1`
- `OVERLAY_AFTER_CAMERA_INDEX` = `1`

**Public vars**
- `var dev_vision: bool = false`
- `var light_vision: bool = false`
- `var heat_vision: bool = false`

**Public API**
- `func setup(room_ref: Node2D, fog_of_war_ref: Node2D) -> void:`
- `func toggle_dev() -> void:`
- `func toggle_light() -> void:`
- `func toggle_heat() -> void:`
- `func request_redraw() -> void:`
- `func is_shadow_overlay_visible() -> bool:`
- `func attach_board3d(live: Node3D) -> void:`

---

## debug/

### `actor_viability_bench.gd`

extends `RefCounted` · 296 lines

`godot/scripts/debug/actor_viability_bench.gd`

> ActorViabilityBench — can the engine carry a richer character model? (dev-only, CHARACTER_MASTER_PLAN viability test, 2026-10-20) Spawns `count` copies of a candidate rig on the live 3D board, lit the board's way (`actor_mesh3d.gdshader`, exactly the conversion `ActorMesh3D._apply_board_light()` does), so a handset run measures the real material, the real skinning and the real draw-call count of the candidate (the first agent, the baseline until 2026-12-19, is gone; its numbers are in docs/measurements): `agent_<light|full>_<female|male>[_nocoat]` — the Tripo Agents of ACTOR D87 / D91 (`ModelPaths.agent_rig()`): 65 Mixamo joints, the DRESSED set only (coat, hat, the coated shirt / trousers / belt, the hat's hair), each piece its own surface. They stand in their rest pose with the material's flat albedo (the palette and the painted head live in Blender's look, not in the glb): this measures triangles, joints, surfaces and draw calls, the T4 question (light vs full on the Moto), not how they look. `agent_base_<female|male>` — the D99 base FULL, as `tripo_export_base.py` exports it (`AGENT_<FIG>_BASE_A.glb`: no hat, the coat with its corrective keys, `ACTOR` D103); with `_clip_<idle|walk|run>` the clip's key is held at 1 (the per-clip way). `_nokeys` (before `_clip_`) loads its twin with every key baked at its value and removed (`..._NOKEYS.glb`: the same coat, no keys), so the two runs differ by the keys' cost alone. `..._clip_<id>`: a clip on the Tripo Agent, in place. The game set's clips (`TripoFigure.GAME_CLIPS`: what the game plays, and what an APK carries) come from its library; any other id is decoded from the bank, on the desktop only (the bank is held out of the APK). Scenario op (`scenario_runner.gd`): `actor_bench <agent_*> <count>`. Not a gameplay path, not part of any save. The Quaternius modes (`quat`, `hero_*`) and the costume suffixes that went with them left on 2026-11-04: ACTOR D85 retired that line. The code is in git history, the models in `ARCHIVE/hero_sources/`; the D70-D72 prototype shaders they drove stay in `godot/shaders/`, unwired, for when those features reach the Tripo Agents.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/actor_mesh3d.gdshader"`
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `KEY_OF_CLIP` = `{"idle": "IdleFix", "walk": "WalkFix", "run": "RunFix"}`
- `OFFICIAL_SWING` = `{ "LeftUpLeg": [Vector3.RIGHT, 28.0, 0.0], "RightUpLeg": [Vector3.RIGHT, 28.0, PI], "LeftLeg": [Vector3.RIGHT, 18.0, 0.0], "RightLeg": [Vector3.RIGHT, 18.0, PI], "LeftArm": [Vector3.RIGHT, 22.0, PI], "RightArm": [Vector3.RIGHT, 22.0, 0.0], "Spine1": [Vector3.UP, 6.0, 0.0], }`
- `METRES_TO_UNITS` = `1.0 / 1.6`
- `PIECE_TINT` = `{"Outfit_Coat": Color(0.05, 0.05, 0.06), "Outfit_Hat": Color(0.05, 0.05, 0.06), "Outfit_Shirt": Color(1, 1, 1), "Outfit_Shirt_Coated": Color(1, 1, 1), "Outfit_Trousers": Color(0.12, 0.2, 0.55), "Outfit_Trousers_Coated": Color(0.12, 0.2, 0.55), "Outfit_Tie": Color(0.8, 0.1, 0.1), "Outfit_Belt": Color(0.9, 0.55, 0.1), "Outfit_Belt_Coated": Color(0.9, 0.55, 0.1), "Outfit_Buckle": Color(0.9, 0.9, 0.2), "Outfit_Shoes": Color(0.1, 0.1, 0.1), "Body_Hair": Color(0.35, 0.2, 0.1), "Body_Hair_Hat": Color(0.35, 0.2, 0.1), "Body_Head": Color(0.85, 0.6, 0.5), "Body_Hands": Color(0.85, 0.6, 0.5)}`

---

### `dev_vision_status_panel.gd`

`class_name DevVisionStatusPanel` · extends `Control` · 101 lines

`godot/scripts/debug/dev_vision_status_panel.gd`

> DEV-HUD-01: DEV VISION systems status panel Displays live state of bake, vision, color systems, and debug toggles. Single-source rule: reads live state from owning systems each frame (no internal state copies). Refresh: on-frame timer (fast enough for F6/F7/H/L/V feedback).

**Constants / tuning**
- `UPDATE_INTERVAL` = `0.1`

**Public API**
- `func setup(room_ref: Node) -> void:`

---

### `map_loader_panel.gd`

extends `ConfirmationDialog` · 64 lines

`godot/scripts/debug/map_loader_panel.gd`

**Constants / tuning**
- `MapCatalogClass` = `preload("res://godot/scripts/world/maps/map_catalog.gd")`

**Public API**
- `func setup(room: Node2D) -> void:`

---

### `theme_matrix_debug_view.gd`

`class_name ThemeMatrixDebugView` · extends `CanvasLayer` · 170 lines

`godot/scripts/debug/theme_matrix_debug_view.gd`

> ThemeMatrixDebugView — Visual grid showing all materials × all themes Reveals saturation issues before they reach gameplay. Press F5 to toggle visibility.

**Public vars**
- `var is_active: bool = false`
- `var material_registry`
- `var theme_list: Array[Color] = []`

**Public API**
- `func toggle() -> void:`
- `func render_matrix() -> void:`

---

### `vfx_draw_probe.gd`

`class_name VfxDrawProbe` · extends `RefCounted` · 148 lines

`godot/scripts/debug/vfx_draw_probe.gd`

---

### `voxel_ruler_overlay.gd`

`class_name VoxelRulerOverlay` · extends `Node2D` · 133 lines

`godot/scripts/debug/voxel_ruler_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `VOXEL_TILE_SIZE` = `Vector2i(32, 16)`
- `FLOOR_TILE_SIZE` = `Vector2i(256, 128)`
- `VOXELS_PER_AXIS` = `8`
- `VOXEL_LINE_COLOR` = `Color(0.0, 1.0, 1.0, 0.25)`
- `GU_LINE_COLOR` = `Color(0.0, 1.0, 1.0, 0.5)`
- `VOXEL_LINE_WIDTH` = `0.5`
- `GU_LINE_WIDTH` = `1.0`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var visible_grid: bool = false`

**Public API**
- `func setup(visual_grid_offset: Vector2, room_size: Vector2i) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

## geometry/

### `actor_aim_pose3d.gd`

`class_name ActorAimPose3D` · extends `SkeletonModifier3D` · 220 lines

`godot/scripts/geometry/actor_aim_pose3d.gd`

> ActorAimPose3D — a LAYER on a Tripo Agent: pulls a set of bones along a path of stored poses, on top of whatever clip is playing (MOVEMENT, 2026-11-08). WHY a layer and not a clip: the agent aims standing, walking into it or coming out of it; a clip per combination is a credit per combination, and the arms of a held aim do not depend on the legs. A STOP is a pose (`TripoFigure.POSES`, `pose_<id>` in the game set: rotation tracks, one key) at a `weight` along the path: the first stop is reached from the pose the player wrote this frame, each next one from the stop before. `weight` 0 leaves the skeleton untouched, 1 is the last stop; between two stops each bone takes a smoothed slerp, so the arms come to rest at every stop (a beat where the gun can appear). The caller moves `weight`: a raise and a lowering are the same path read forward and back. A PASSING stop (2026-11-09) is a key the path goes through without resting: the easing spans the resting stops around it. A `SkeletonModifier3D` for the same reason `ActorHeadTurn3D` is: it must run AFTER the AnimationPlayer has posed the skeleton this frame. Children of a skeleton run in order: add this one BEFORE the head turn, so the head reads the spine the aim left.

**Public vars**
- `var weight: float = 0.0`
- `var released: bool = false`

**Public API**
- `func load_shared(skeleton: Skeleton3D, stops: Array, key: String) -> bool:`
- `func load_stops(skeleton: Skeleton3D, stops: Array) -> bool:`
- `func take_last_from(skeleton: Skeleton3D) -> void:`
- `func restore_last() -> void:`
- `func eased_weight(w: float) -> float:`
- `func apply_to(skeleton: Skeleton3D) -> void:`

---

### `actor_breath3d.gd`

extends `SkeletonModifier3D` · 73 lines

`godot/scripts/geometry/actor_breath3d.gd`

> ActorBreath3D: the breath of a figure that waits with something raised, or at a cover (MOVEMENT §11.10, step 6; Director, 2026-12-28). The pose layers hold the idle at one frame, so without it he waits stock-still. A LAYER after the others: his trunk goes back a little as he breathes in and his collar bones rise, and comes down again. His neck and both upper arms take the turn back out, so his head stays level and his hands go along without turning: what he holds in both stays in both, and a gun points where it pointed. No `class_name`: preload it.

**Constants / tuning**
- `KitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `CURVE` = `[[0.0, 0.0], [0.38, 1.0], [0.44, 1.0], [0.90, 0.0], [1.0, 0.0]]`

**Public vars**
- `var breath_s: float = 3.6`
- `var trunk_deg: float = 5.5`
- `var collar_deg: float = 5.0`
- `var fades_s: float = 0.4`
- `var weight: float = 0.0`

**Public API**
- `func setup(skeleton: Skeleton3D) -> bool:`
- `func step(breathes: bool, delta: float) -> void:`

---

### `actor_carry_pose3d.gd`

`class_name ActorCarryPose3D` · extends `SkeletonModifier3D` · 158 lines

`godot/scripts/geometry/actor_carry_pose3d.gd`

> ActorCarryPose3D — the arms of a figure carrying its weapon at ease (ENEMIES §12.19, 2026-12-18): one HOLD at a time (both hands low, one hand up, on the shoulder...) laid over whatever clip plays, and an eased passage from any hold to any other, even when it is changed halfway. Not `ActorAimPose3D`: that is one path read forward and back, and the holds have no order. A hold keys only the arms it uses, so in a one-handed one the other arm is the clip's and swings with the walk. The weapon rides the right hand, which grips it the same way in every hold. `STOWED` (a pistol, 2026-12-19) is the hold with no weapon in the hand: it keys nothing, and `in_hand` says where the owner draws the gun. A child of the skeleton like the other layers: it runs after the AnimationPlayer, and before the aim, which starts from the pose it leaves.

**Constants / tuning**
- `VIA` = `{"shoulder": "one_up"}`
- `STOWED` = `"stowed"`
- `REACH` = `"reach"`
- `LIFT` = `"lift"`
- `LEG_SHARE` = `{REACH: 0.8, LIFT: 0.5}`

**Public vars**
- `var weight: float = 1.0`
- `var hold: String = ""`
- `var in_hand: bool = true`

**Public API**
- `func load_holds(skeleton: Skeleton3D, poses: Dictionary, key: String) -> bool:`
- `func has_hold(id: String) -> bool:`
- `func go_to(id: String, seconds: float) -> void:`
- `func holding() -> bool:`
- `func settled() -> bool:`
- `func asleep() -> bool:`

---

### `actor_cover_stance3d.gd`

extends `"res://godot/scripts/geometry/actor_turn_stance3d.gd"` · 1479 lines

`godot/scripts/geometry/actor_cover_stance3d.gd`

> ActorCoverStance3D: how he stands behind a cover (MOVEMENT §11.10, the Director's four sheets, 2026-12-26): PRESSED to the wall while he waits, his back on it and his eyes toward the end he would look round; OUT to look or to shoot, turned to that end a short step off, his feet still behind the wall and his trunk leaned past it from the waist. Behind a LOW cover he waits on one knee, facing it (LOW), and to shoot goes straight up (UP) and down again: that passage is the crouch's own clip, forwards and backwards. Kneeling by the player's order behind a TALL cover he waits on the same knee in the middle of his GU (LOW with an `end`), where no guard on the diagonal past that end sees him (Director, 2026-12-28: *"Sim, mais pra dentro"*); to look or to shoot he goes along the wall to it, a step of each foot, and leans out past it (ROUND), and to throw he goes there too (BRINK). But for that one no clip and no pose file: it takes what the layers under it hold (the idle, a gun low in both hands, a gun aimed) and stands that body somewhere else, so whatever he holds comes with him. Drawn, a pistol waits by his face with the muzzle up, a long gun upright before him. A passage goes from one place to the next with the feet planted but for the one that steps, and backwards it is the way back; on his way from cover to cover it is made while he already goes, or still comes to a halt. The cover's frame: +Z is the way to the wall, +X is his left when he faces it, the origin the middle of his GU, lengths the 1 m figure's. A PLACE is {"kind", "yaw", "wall_yaw", "end", "wall"}: `wall` is how far the cover's near face is, and he goes up to it (Director, 2026-12-27: *"colada na parede (edge) da GU, conforme a situação"*); "stand" is he as the layers have him, facing `yaw`; the two others face by the wall (`wall_yaw`) and by `end`: 1 it ends on his left as he faces it, -1 on his right, 0 on neither. No `class_name`: preload it.

**Constants / tuning**
- `CoverHandsRef` = `preload("res://godot/scripts/geometry/cover_hands.gd")`
- `STAND` = `"stand"`
- `PRESSED` = `"pressed"`
- `OUT` = `"out"`
- `LOW` = `"low"`
- `PEEK` = `"peek"`
- `UP` = `"up"`
- `ROUND` = `"round"`
- `BRINK` = `"brink"`
- `ASIDE` = `"aside"`
- `ARMS` = `["Shoulder", "Arm", "ForeArm", "Hand"]`
- `OUT_AIMS` = `0.62`
- `LONG_UP` = `0.4`
- `HEAD` = `["Neck", "Head"]`
- `LETS_GO` = `0.45`
- `ON_KNEE` = `[LOW, BRINK, ROUND, PEEK]`
- `LEANS_FROM` = `0.42`
- `THERE_BY` = `0.6`
- `GUN_OFF` = `0.02`
- `WRIST_OFF` = `0.035`
- `HAND_OFF_WALL` = `0.085`
- `TIP_OFF_WALL` = `0.05`
- `OVER_EDGE` = `0.03`
- `OFF_EDGE` = `Vector2(0.8, -0.6)`
- `LEAN_ARM_KNEE` = `0.3`
- `LEAN_HEAD_KNEE` = `0.38`
- `LEAN_HEAD` = `0.4`
- `LEAN_ARM` = `0.2`
- `LEAN_MORE` = `0.53`
- `LOOK_TURNED` = `0.72`
- `LOOK_LEANS` = `0.4`
- `TURNS` = `0.35`
- `FOOT_WIDE` = `0.04`
- `TOES_LONG` = `0.05`
- `FOOT_STEEP` = `Vector2(0.2, 0.5)`
- `KNEE_RISES` = `0.04`
- `KNEE_EASES` = `0.35`

**Public vars**
- `var kneel: Animation = null`
- `var kneel_s: float = 0.625`
- `var armed: float = 0.0`
- `var pressed: Dictionary = {"side": 0.12, "open": 18.0, "apart": 0.085, "ahead": 0.05, "drop": 0.018, "near_foot": 42.0, "far_foot": 8.0, "look": 62.0}`
- `var out: Dictionary = {"side": 0.30, "most": 0.44, "arm": 0.075, "gap": 0.245, "feet": 0.235, "apart": 0.135, "stagger": 0.05, "drop": 0.03, "toes": 16.0, "lean": 23.0, "head_level": 0.6, "eyes": 0.03}`
- `var look: Dictionary = {"lean": 0.7, "hips": 0.15, "gap": 0.13, "gap_gun": 0.182, "gap_long": 0.225, "knee_lean": 1.05, "knee_eyes": -0.12, "apart": 0.09, "feet": 0.02, "drop": 0.03, "toes": 14.0, "head_level": 0.35, "eyes": 0.012, "off": -0.005, "clear": 0.085}`
- `var clear: float = 0.045`
- `var long_clear: float = 0.06`
- `var aims: float = 0.0`
- `var ready_hands: Vector3 = Vector3(0.0, 0.02, 0.145)`
- `var ready_pitch: float = 74.0`
- `var low_ready_hands: Vector3 = Vector3(0.0, -0.045, 0.125)`
- `var low_ready_pitch: float = 55.0`
- `var long_ready: Dictionary = {"hands": Vector3(-0.085, -0.11, 0.135), "pitch": 82.0, "lean": 0.0, "roll": 14.0, "right": Vector3(-0.35, -1.0, -0.5), "left": Vector3(0.7, -1.0, 0.1), "left_most": 0.075}`
- `var long_look: Dictionary = {1: [Vector3(-0.03, 0.0, 0.0), -5.0], -1: [Vector3(0.03, 0.0, 0.0), 20.0]}`
- `var long_over: Dictionary = {"most": 0.21, "ahead": 1.2, "roll": 40.0}`
- `var long_reach: float = 0.05`
- `var long_side: Dictionary = {"at": Vector3(-0.1, -0.24, 0.05), "room": 0.1, "wide": 0.6, "leaves": 0.45, "comes": 0.2}`
- `var long_closer: float = 0.024`
- `var round_: Dictionary = {"sway": 0.13, "sway_to_look": 0.03, "most": 1.0, "enough": 0.75, "lean": 14.0, "head_level": 0.7, "behind": 0.025, "rises": 0.05}`
- `var knee_off: float = 0.042`
- `var seconds: Dictionary = {"stand": 0.95, "up": 0.5, "out": 0.85, "look": 1.1, "peek": 0.55, "along": 0.7, "round": 0.95, "brink": 0.57, "go": 0.95, "round_knee": 0.55}`
- `var idle: Dictionary = {}`
- `var idle_at: Vector3 = Vector3.ZERO`
- `var back: float = 0.09`
- `var edge: float = 0.408`
- `var past: float = 0.0`
- `var top: float = 0.0`
- `var body_yaw: float = 0.0`
- `var drawn: float = 0.0`
- `var low: float = 0.0`
- `var gun: Transform3D = Transform3D.IDENTITY`
- `var gun_hand: String = "Right"`
- `var long_gun: bool = false`
- `var gun_ahead: Vector3 = Vector3.RIGHT`
- `var gun_up: Vector3 = Vector3.UP`
- `var gun_ends: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]`
- `var gun_wide: float = 0.0`
- `var gun_shown: bool = false`
- `var reaching: float = 1.0`
- `var gun_held: bool = false`
- `var gun_in: Dictionary = {"Right": Transform3D.IDENTITY, "Left": Transform3D.IDENTITY}`
- `var under: Vector3 = Vector3.ZERO`
- `var thrown: float = 0.0`
- `var held_tip := Vector3.INF`
- `var held_butt := Vector3.ZERO`
- `var held_under := Vector3.ZERO`
- `var other: float = 0.0`
- `var over_it: bool = false`
- `var out_to_throw: float = 0.0`
- `var gone_from_hand: bool = false`
- `var aside: Dictionary = {"past": 0.06, "hand": 0.17, "leans": 0.2, "most": 0.6, "off": 0.18, "off_low": 0.44, "hand_low": 0.12}`
- `var throwing: float = 0.0`
- `var from: Dictionary = {}`
- `var to: Dictionary = {}`
- `var u: float = 1.0`
- `var goal: Dictionary = {}`
- `var here: Vector3 = Vector3.ZERO`
- `var moving: bool = false`
- `var stays_low: bool = false`
- `var peek_: Dictionary = {"eyes": 0.1, "least": 0.0, "most": 0.6}`
- `var duck: Dictionary = {"eyes": 0.02, "drop": 0.06, "lean": 28.0, "level": 0.6}`
- `var skirt: float = 0.0`
- `var turns_off: float = 0.07`
- `var turns_wide: float = 0.6`
- `var wide: Array = [[[0.0, 0.34, 0.5], [0.42, 0.82, 1.0]], [[0.14, 0.54, 0.5], [0.62, 1.0, 1.0]]]`
- `var clear_of_leg: float = 0.09`
- `var foot_lift: float = 0.035`
- `var turns_first: bool = false`
- `var from_knee: bool = false`

**Public API**
- `func lets_go() -> bool:`
- `func there() -> bool:`
- `func over() -> bool:`
- `func step(delta: float) -> void:`
- `func down_there() -> bool:`
- `func down() -> float:`
- `func apply_to(skeleton: Skeleton3D) -> void:`
- `func on_the_knee(skeleton: Skeleton3D, live: Dictionary) -> Dictionary:`

---

### `actor_gesture3d.gd`

extends `SkeletonModifier3D` · 91 lines

`godot/scripts/geometry/actor_gesture3d.gd`

> ActorGesture3D: what his trunk, his head, his arms and his fingers do over whatever pose he is in, his hips and his legs left alone (MOVEMENT §11.6; Director, 2027-01-01: he acts crouched, or at his cover, without getting up). A LAYER after the cover's: first it READS how he is there (`read`), the clip is worked out from that, and then it plays it (`play`), from that pose and back to it. No `class_name`: preload it.

**Constants / tuning**
- `KitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `STAYS` = `["Hips", "UpLeg", "Leg", "Foot", "ToeBase", "Toe_End"]`
- `EDGE_S` = `0.12`

**Public vars**
- `var t: float = 0.0`

**Public API**
- `func read() -> void:`
- `func pose() -> Animation:`
- `func play(skeleton: Skeleton3D, clip: Animation, whole: bool = false) -> void:`
- `func playing() -> bool:`
- `func step(delta: float) -> void:`

---

### `actor_head_turn3d.gd`

`class_name ActorHeadTurn3D` · extends `SkeletonModifier3D` · 27 lines

`godot/scripts/geometry/actor_head_turn3d.gd`

> ActorHeadTurn3D — turns a live rig's head, or its trunk (2026-12-19), about the vertical, on top of whatever action is playing (R3D-ACTORS, the mesh half of `ActorPose`'s head layer). A `SkeletonModifier3D` because it has to run AFTER the AnimationPlayer has posed the skeleton this frame; a bone pose written from `_process` would be overwritten by the next seek. `yaw` is relative to the body (`ActorMesh3D` clamps it to `ActorPose.HEAD_YAW_LIMIT_DEG`), about the skeleton's up axis, so a crouched figure whose neck is pitched still turns its head around the vertical rather than around its own tilted neck.

**Public vars**
- `var yaw: float = 0.0`
- `var bones: PackedInt32Array = PackedInt32Array()`

---

### `actor_launch_pitch3d.gd`

`class_name ActorLaunchPitch3D` · extends `SkeletonModifier3D` · 88 lines

`godot/scripts/geometry/actor_launch_pitch3d.gd`

> ActorLaunchPitch3D — the grenade launcher's arms pitched to the arc's launch angle (MOVEMENT MV-6, the Director's plan of 2026-11-27: "em runtime, usamos o mesmo mecanismo da granada de mão", the arms following the parabola as the aimed cell changes). A LAYER after the recoil (`ActorRecoil3D`), on the same rule: both arm joints take ONE world rotation about the barrel's lateral axis, each about its own shoulder, so the hands rise together and the grip on the gun holds (the shoulder line lies along that axis, so the two pivots move the hands as one body). The barrel is read from the pose this frame (the hand that carries the gun, the gun's place in that hand, its muzzle), so the turn is exactly what brings it from where the draw left it to `elevation`, with no feedback from the turn itself. Off (`aiming` false), it eases back to zero and then leaves the skeleton untouched.

**Constants / tuning**
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`

**Public vars**
- `var follow_rad_s: float = deg_to_rad(120.0)`
- `var blend_s: float = 0.2`
- `var max_turn_deg: float = 55.0`
- `var aiming: bool = false`
- `var elevation: float = 0.0`
- `var hand_bone: int = -1`
- `var gun_in_hand: Transform3D = Transform3D.IDENTITY`
- `var muzzle: Vector3 = Vector3.INF`

**Public API**
- `func setup(skeleton: Skeleton3D) -> bool:`
- `func busy() -> bool:`
- `func barrel(skeleton: Skeleton3D) -> Vector3:`
- `func apply_to(skeleton: Skeleton3D, w: float) -> void:`

---

### `actor_mesh3d.gd`

`class_name ActorMesh3D` · extends `Node3D` · 3292 lines

`godot/scripts/geometry/actor_mesh3d.gd`

> ActorMesh3D — an actor as a live skinned mesh on the 3D board (RENDER3D R3D-ACTORS, `ACTOR` D64). THE MESH SHOWS, `ActorPose` DECIDES (step 3, the bridge). The contract the retired `ActorBillboard3D` kept: the sprite still owns every decision — facing (D44's four, D47's snap at the GU boundary), posture, grip, weapon, the walk's progress, the throw and the head's grid angle — and this node reads them each frame through `ActorPose.mesh_state()` and turns them into a yaw, an action and a time. Nothing in the actor's logic knows which of the two draws it. A clip is never PLAYED: it is SEEKED, so the walk stays locked to the ground covered and the throw to the pose's own clock, which is what fires `throw_released`. LIT the board's way (`actor_mesh3d.gdshader`: no Godot light, one cell-plane fetch; Moto: 9 walking rigs +1.0 ms), its materials kept in sync by `Board3DLive.register_prop_light_material()` exactly as a prop's are. PLACED in BASE world coordinates: the feet are the sprite's 2D position through `Board3DLive.ground_point()` (the N lattice in every view), the yaw is the base grid step's, so a camera yaw turns the figure with the board for free. THE FIGURE (MOVEMENT MV-4, 2026-11-05) is a Tripo one on the Mixamo skeleton: the agent's is the male unless `TRIPO_FIGURE=female`, a guard's is its family's (`TRIPO_BY_FAMILY`). The first rig (`agent_live.glb`, 20 joints) left on 2026-12-19 with its officer. The agent wears the LIGHT Agent (`TripoFigure`: 65 Mixamo joints, the dressed set, the coat two-sided, its emblem, the legs pushing it) and plays the game set's clips: `idle` on its own clock while the actor stands, the move clip (`TRIPO_MOVE`, `walk` by default) while it walks, phased by the GROUND it covers (one pass of the clip per its `travel_m`), so the feet do not slide at any step length. Facing (D44, D47's snap), position and gravity are this node's, unchanged. THE PISTOL (2026-11-08): with `weapon` `_pistol` and `grip` `_aimed` the aim layer (`ActorAimPose3D`, `AIM_STOPS`) takes the arms from the clip through the draw (fists at the sternum, the gun comes out of the coat) to a two-handed aim, and back on cancel. THE LONG GUNS (2026-11-22, `FAMILY_DRAWS`): a weapon held as the shotgun draws on its own timeline, out of the coat's right flap with the left hand, to the hip or on to the shoulder (`ActorPose.shot_stance`). Kneeling, the same draw over the kneel's legs, all the way to the shoulder (`KneelDraw`). A SHORT one goes with the Agent low in both hands (2026-12-25, `_low_of`), on a stealth walk of his own (`GAIT_PASSAGES` "sneak"), a long one at his hip in a fight. Not yet on that figure (2026-11-08): prone, the clip transitions (a snap, D47's default) and the corrective coat keys (`ACTOR` D103, only on the base).

**Signals**
- `signal eyes_moved`

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/actor_mesh3d.gdshader"`
- `SILHOUETTE_SHADER_PATH` = `"res://godot/shaders/actor_mesh_silhouette3d.gdshader"`
- `SILHOUETTE_PRIORITY` = `20`
- `SHADOW_SHADER` = `"res://godot/shaders/ground_overlay3d.gdshader"`
- `SHADOW_LIFT` = `0.005`
- `CONTACT_SHADOW_OPACITY` = `1.0`
- `CONTACT_SHADOW_RADIUS` = `0.27`
- `CONTACT_SHADOW_RINGS` = `[[0.35, 0.6], [1.0, 0.0]]`
- `CONTACT_SHADOW_SEGMENTS` = `32`
- `EYE_ABOVE_HEAD_BONE` = `0.07`
- `EYE_AHEAD_OF_HEAD_BONE` = `0.06`
- `HeadTurnRef` = `preload("res://godot/scripts/geometry/actor_head_turn3d.gd")`
- `TRIPO_BY_FAMILY` = `{ "_enemy_white": {"figure": "male", "enemy": ["FID", "guard_male", "ENEMY_FID_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_fid_male_head.png", "Enemy_body": "enemy_fid_male_body.png"}, "weapon": "shotgun"}, "_biker_female": {"figure": "female", "enemy": ["BUNSEN", "biker_female", "ENEMY_BIKER_FEMALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_biker_female_head.png", "Enemy_body": "enemy_biker_female_body.png", "Enemy_hair": "enemy_biker_female_hair.png"}}, "_biker_male": {"figure": "male", "enemy": ["BUNSEN", "biker_male", "ENEMY_BIKER_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_biker_male_head.png", "Enemy_body": "enemy_biker_male_body.png"}}, "_soldier_male": {"figure": "male", "enemy": ["CALM_WATERS", "soldier_male", "ENEMY_SOLDIER_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_soldier_male_head.png", "Enemy_body": "enemy_soldier_male_body.png"}}, "_corp_male": {"figure": "male", "enemy": ["CORP", "corp_male", "ENEMY_CORP_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_corp_male_head.png", "Enemy_body": "enemy_corp_male_body.png"}}, ## The HEAD POOL (ENEMIES_MASTER_PLAN §12.16, 2026-12-17): the bench's heads on the Agent's shared coatless body (enemy_pool_export.py), ## so every grip and clip is the Agent's. `scale` (optional) makes the whole figure taller, the weapon in its hand with it. ## `body` (§12.18, 2026-12-18): the one clothed body every thug of the figure wears (enemy_pool_pack.py); the thug's own model is then ## only its head and hands, put on that body's skeleton (`_tripo_scene`). ## `weapon` (2026-12-18): the main weapon in sight, carried casually in the holds the game set has for it (`pose_carry_<weapon>_<hold>`, tools/carry_pose.gd). ## `stow` (2026-12-19): where this one keeps a pistol when his map gives him one (`TripoFigure.STOW_PLACES`, `HOLSTERS`). "_pool_biker_male": {"figure": "male", "enemy": ["BUNSEN", "biker_male", "ENEMY_BIKER_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_biker_male_pool_body.png", "Enemy_head": "enemy_biker_male_head.png"}, "scale": 1.1, "weapon": "shotgun_sawed_off", "stow": "front"}, "_pool_corp_male": {"figure": "male", "enemy": ["CORP", "corp_male", "ENEMY_CORP_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_corp_male_pool_body.png", "Enemy_head": "enemy_corp_male_head.png"}, "weapon": "submachine_gun", "stow": "armpit"}, "_pool_soldier_male": {"figure": "male", "enemy": ["CALM_WATERS", "soldier_male", "ENEMY_SOLDIER_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_soldier_male_pool_body.png", "Enemy_head": "enemy_soldier_male_head.png"}, "scale": 1.1, "weapon": "assault_rifle", "stow": "belt"}, "_pool_guard_male": {"figure": "male", "enemy": ["FID", "guard_male", "ENEMY_GUARD_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_guard_male_pool_body.png", "Enemy_head": "enemy_fid_male_head.png"}, "weapon": "shotgun", "stow": "belt"}, "_pool_biker_female": {"figure": "female", "enemy": ["BUNSEN", "biker_female", "ENEMY_BIKER_FEMALE_POOL.glb"], "body": "POOL_BODY_FEMALE.glb", "maps": {"Enemy_body": "enemy_biker_female_pool_body.png", "Enemy_head": "enemy_biker_female_head.png", "Enemy_hair": "enemy_biker_female_hair.png"}, "weapon": "shotgun_sawed_off", "stow": "back"}, }`
- `METRES_TO_UNITS` = `1.0 / 1.6`
- `CARRY_EASE_S` = `0.15`
- `GRIP_TRUNK_DEG` = `-40.0`
- `GRIP_ARMS_S` = `0.2`
- `TRAIL_FROM_S` = `0.30`
- `TRAIL_TO_S` = `0.80`
- `CARRY_BRACE_S` = `0.25`
- `CARRY_ONE_S` = `Vector2(5.0, 9.0)`
- `CARRY_TWO_S` = `Vector2(3.0, 5.0)`
- `CARRY_CHANGE_S` = `0.8`
- `CARRY_WALK_S` = `0.4`
- `CARRY_STOWED_S` = `Vector2(9.0, 18.0)`
- `CARRY_OUT_HOLDS` = `Vector2i(2, 3)`
- `CARRY_CLOSE_RATE` = `25.0`
- `HOLSTERS` = `{"belt": "HOLSTER_BELT_%s.glb", "armpit": "HOLSTER_ARMPIT_%s.glb"}`
- `CARRY_RAISE_S` = `0.55`
- `CARRY_LOWER_S` = `0.45`
- `CARRY_ALERT_S` = `0.35`
- `ALERT_HOLDS` = `["hip", "low"]`
- `ALERT_TRUNK_SHARE` = `0.55`
- `ALERT_TRUNK_LIMIT_DEG` = `35.0`
- `TRUNK_BONES` = `["Spine", "Spine1", "Spine2"]`
- `FIGURE_PRIORITY` = `1`
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `TRIPO_FIGURE_FLAG` = `"TRIPO_FIGURE"`
- `AGENT_FIGURE_DEFAULT` = `"male"`
- `TRIPO_MOVE_FLAG` = `"TRIPO_MOVE"`
- `TRIPO_MOVE_DEFAULT` = `"walk"`
- `TRIPO_RUN` = `"run"`
- `TRIPO_IDLE` = `"idle"`
- `IDLE_BENDS` = `"scratch"`
- `CROUCH_CLIP` = `"crouch"`
- `ImpactBurst3DRef` = `preload("res://godot/scripts/geometry/impact_burst3d.gd")`
- `ActorAimPoseRef` = `preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")`
- `SwingTrail3DRef` = `preload("res://godot/scripts/geometry/swing_trail3d.gd")`
- `DroppedWeaponsRef` = `preload("res://godot/scripts/geometry/dropped_weapons3d.gd")`
- `ActorCarryPoseRef` = `preload("res://godot/scripts/geometry/actor_carry_pose3d.gd")`
- `IdleActsRef` = `preload("res://godot/scripts/geometry/idle_acts.gd")`
- `WallVisitRef` = `preload("res://godot/scripts/geometry/wall_visit.gd")`
- `ActorRaisePoseRef` = `preload("res://godot/scripts/geometry/actor_raise_pose3d.gd")`
- `ActorGestureRef` = `preload("res://godot/scripts/geometry/actor_gesture3d.gd")`
- `ActorCoverStanceRef` = `preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")`
- `ActorBreathRef` = `preload("res://godot/scripts/geometry/actor_breath3d.gd")`
- `ActorTurnStanceRef` = `preload("res://godot/scripts/geometry/actor_turn_stance3d.gd")`
- `AimSequenceRef` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `GrenadeDrawRef` = `preload("res://godot/scripts/geometry/grenade_draw.gd")`
- `PackDrawRef` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `KneelDrawRef` = `preload("res://godot/scripts/geometry/kneel_draw.gd")`
- `BowlThrowRef` = `preload("res://godot/scripts/geometry/bowl_throw.gd")`
- `AIM_STOPS` = `[["draw_pistol", 0.5], ["step_pistol", 0.7, true], ["aim_pistol", 1.0]]`
- `AIM_RAISE_S` = `0.36`
- `AIM_LOWER_S` = `0.24`
- `PISTOL_SHOWN_FROM` = `0.5`
- `DRAW_COAT_SHAPE` = `"DrawFix"`
- `DRAW_COAT_CLOSED_AT` = `0.75`
- `ActorRecoilRef` = `preload("res://godot/scripts/geometry/actor_recoil3d.gd")`
- `ActorLaunchPitchRef` = `preload("res://godot/scripts/geometry/actor_launch_pitch3d.gd")`
- `ShellCasingsRef` = `preload("res://godot/scripts/geometry/shell_casings3d.gd")`
- `ShotProjectilesRef` = `preload("res://godot/scripts/geometry/shot_projectiles3d.gd")`
- `SHOT_HOLD_S` = `0.6`
- `EJECT_PORT` = `Vector3(0.06, 0.03, 0.0)`
- `EJECT_RIGHT_M` = `0.8`
- `EJECT_UP_M` = `1.2`
- `EJECT_BACK_M` = `0.2`
- `THROW_TURN_RAD_S` = `TAU`
- `AIM_FACING_EPS_RAD` = `0.0087`
- `AIM_TRUNK_MOST_RAD` = `PI * 0.25 + 0.01`
- `AIM_TRUNK_RATE` = `12.0`
- `AIM_TRUNK_RAD_S` = `PI * 1.25`
- `SOURCE_MATERIAL_META` = `&"source_material"`
- `EYES_BEARING_MIN` = `0.2`
- `DRAW_CROUCH` = `"draw_crouch_pistol"`
- `FAMILY_DRAWS` = `{ "pistol": {"standing": AimSequenceRef.PISTOL_DRAW, "crouch": DRAW_CROUCH}, "shotgun": {"standing": AimSequenceRef.LONG_DRAW, "crouch": AimSequenceRef.LONG_DRAW}, }`
- `FROM_PACK` = `"pack/"`
- `RISE_CLIPS` = `{"run": "crouch_run", "walk": "crouch_walk", "sneak": "crouch_sneak", "creep": "crouch_creep"}`
- `LOW_HOLD` = `"hold_pistol_%s"`
- `LOW_DOWN_S` = `0.45`
- `LOW_UP_S` = `0.55`
- `LOW_CHANGE_S` = `0.3`
- `LOW_STEADY` = `0.6`
- `LOW_STEADY_S` = `0.2`
- `STEADY_BONES` = `["Spine", "Spine1", "Spine2", "Neck", "Head"]`
- `GAIT_PASSAGES` = `{ "run": {"clip": "run", "start": "run_start", "stops": {"l": "run_stop_l", "r": "run_stop_r"}, "contacts": [[14.0, "r"], [21.0, "l"], [29.0, "r"], [36.0, "l"]]}, "walk": {"clip": "walk", "start": "walk_start", "stops": {"l": "walk_stop"}, "contacts": [[22.0, "l"], [50.0, "l"]]}, "sneak": {"clip": "sneak", "start": "sneak_start", "stops": {"l": "sneak_stop"}, "contacts": [[22.0, "l"]]},   ## the stealth walk (2026-12-25), one stride a pass "creep": {"clip": "creep", "start": "", "stops": {"l": "creep_stop"}, "contacts": [[14.0, "l"]], "coat": "CrouchFix_f16"},   ## the crouched one (2026-12-31): off his knee and back onto it, the kneel's coat key on }   ## contacts: the clip's footfalls, 24 fps frames (the run's 36 = its next loop's 6; the game walk is two cycles, 56 frames)`
- `PHASE_K_RANGE` = `Vector2(0.7, 1.4)`
- `IDLE_COAT_KEY` = `"IdleFix"`
- `WALK_COAT_KEY` = `"WalkFix"`
- `RUN_COAT_KEY` = `"RunFix"`
- `ACT_BLEND_S` = `0.45`
- `LOOK_HELD_S` = `Vector2(0.38, 0.60)`
- `TAKEN_BLEND_S` = `0.25`
- `WALL_FACE_GU` = `0.375`
- `WALL_LONG_GUN_HOLD` = `"two_low"`
- `VISIT_HEAD_FROM_BODY_DEG` = `110.0`
- `VISIT_HEAD_RAD_S` = `2.6`
- `HEAD_RAD_S` = `8.0`
- `TRUNK_RAD_S` = `4.0`
- `IDLE_REFERENCE_FRAME` = `90.0`
- `FALL_GU_S` = `3.0`
- `CLIMB_GU_S` = `1.5`
- `REVEAL_PALETTES` = `{ &"agent": {"stripe_a": Color(0.86, 0.96, 1.0), "stripe_b": Color(0.16, 0.28, 0.38), "outline_color": Color(1.0, 1.0, 1.0)}, &"agency": {"stripe_a": Color(0.46, 0.64, 1.0), "stripe_b": Color(0.08, 0.14, 0.40), "outline_color": Color(0.30, 0.56, 1.0)}, &"militia": {"stripe_a": Color(1.0, 0.52, 0.36), "stripe_b": Color(0.40, 0.10, 0.06), "outline_color": Color(1.0, 0.34, 0.18)}, &"corporation": {"stripe_a": Color(1.0, 0.84, 0.30), "stripe_b": Color(0.38, 0.28, 0.04), "outline_color": Color(1.0, 0.74, 0.12)}, &"network": {"stripe_a": Color(0.46, 0.96, 0.62), "stripe_b": Color(0.06, 0.30, 0.14), "outline_color": Color(0.28, 0.90, 0.46)}, }`
- `THROW_LOW` = `"|low"`
- `COVER_WALL_MOST_GU` = `0.625`
- `COVER_SKIRT` = `0.09`
- `COVER_LOW_MOST_GU` = `0.875`
- `COVER_PAST_SPEED` = `0.25`
- `COVER_HIPS_AIM` = `0.4`
- `COVER_READY_FROM` = `0.55`
- `CUT_POINTS_GU` = `[0.15, 0.45, 0.75, 1.05]`

**Public vars**
- `var eyes_at := Vector3.INF`
- `var eyes_yaw: float = NAN`
- `var eyes_down: float = 0.0`
- `var drum_turns_per_s: float = 4.0`
- `var reveal_behind_walls: bool = false:`
- `var silhouette_phase: float = 0.0:`
- `var reveal_faction: StringName = &"":`

**Public API**
- `func setup_actor(board: Node3D, source: ActorPose) -> bool:`
- `func armed() -> bool:`
- `func clip_seconds(id: String) -> float:`
- `func skeleton() -> Skeleton3D:`
- `func clips() -> AnimationLibrary:`
- `func add_clip(id: String, clip: Animation) -> void:`
- `func wear_tie(bone: String, at: Transform3D) -> void:`
- `func take_tie(bone: String) -> Node3D:`
- `func has_clip(id: String) -> bool:`
- `func drop_weapon() -> Node3D:`
- `func throw_release_seconds(usual: float) -> float:`
- `func throw_release_global() -> Vector3:`
- `func fire_projectile(to: Vector3, normal: Vector3, host: Vector3i) -> bool:`
- `func figure_name() -> String:`
- `func family_scale() -> float:`
- `func weapon_out() -> bool:`
- `func goes_low(fighting: bool) -> bool:`
- `func may_set_off() -> bool:`
- `func weapon_drawn() -> bool:`
- `func weapon_at_stance() -> bool:`
- `func arms_busy() -> bool:`
- `func turn_clip_for(quarters: int) -> String:`
- `func shot_ready() -> bool:`
- `func facing_aim() -> bool:`
- `func fire_kick() -> bool:`
- `func muzzle_global() -> Vector3:`
- `func grenade_in_hand() -> bool:`
- `func hand_grenade_world() -> Vector3:`
- `func cover_settled() -> bool:`
- `func gesture() -> ActorGestureRef:`
- `func faces_his_way() -> bool:`
- `func on_his_feet() -> bool:`
- `func cover_at_his_back() -> bool:`
- `func cover_ahead() -> Vector2:`
- `func cover_lets_go() -> bool:`
- `func head_offset_px() -> Vector2:`
- `func chest_global() -> Vector3:`
- `func follow_eyes() -> void:`
- `func visit_heading() -> float:`
- `func fully_crouched() -> bool:`
- `func stop_side_for(length: float) -> String:`
- `func set_status_tint(color: Color, pulse: float) -> void:`

---

### `actor_raise_pose3d.gd`

`class_name ActorRaisePose3D` · extends `ActorAimPose3D` · 90 lines

`godot/scripts/geometry/actor_raise_pose3d.gd`

> ActorRaisePose3D — a pistol already in the hands raised to the aim (a guard who sees the agent; Director, 2026-12-19). The agent's draw starts from one frame of the idle and comes out of a coat; this one starts from WHATEVER the figure is doing, the idle at any frame and the arms wherever the carry has them (`ActorCarryPose3D`), and ends at the same last pose. Read forward and back like any path of `ActorAimPose3D`, with one stop, the aim. Two things a blend of the joints does not keep are worked out on each frame of the way: the left hand stays with the gun the right one carries (the joints alone part them by 6 cm of the 1 m figure), and the feet step into the stance one at a time, the other one still on the floor.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `STEPS` = `{"RightFoot": Vector2(0.0, 0.5), "LeftFoot": Vector2(0.5, 1.0)}`
- `STEP_LIFT` = `0.03`
- `HANDS` = `["RightHand", "LeftHand"]`
- `ARM_SPAN` = `0.998`

**Public API**
- `func apply_to(skeleton: Skeleton3D) -> void:`

---

### `actor_recoil3d.gd`

`class_name ActorRecoil3D` · extends `SkeletonModifier3D` · 152 lines

`godot/scripts/geometry/actor_recoil3d.gd`

> ActorRecoil3D — the kick of a shot on a Tripo Agent's upper body (MOVEMENT, 2026-11-12; the long guns' kick 2026-11-22). A LAYER after the aim (`ActorAimPose3D`): on `kick()` the joints of the shot's PROFILE pitch up about the gun's own lateral axis (taken at the kick), fast, then ease back to wherever the aim layer holds them. Nothing is stored between shots: the envelope is a function of the time since the kick, and at zero it leaves the skeleton untouched. Each joint takes the same world rotation on both sides, so the hands rise together and the grip holds. Procedural on purpose: an upper-body reaction of a fraction of a second needs no clip (the in-house rule of 2026-11-08: credits are for whole-body motion). THE PROFILES (`profiles`, chosen by `ActorMesh3D.fire_kick()` from the hold family and the stance): - "pistol" (2026-11-12): the arms, forearms and wrists; the gun also kicks in the hand (`gun_deg` up about its grip, `gun_back` along the barrel). - "shotgun:hip" / "shotgun:aimed" (2026-11-22, the Director: the long gun's two shots get a recoil): the TRUNK rocks back (Spine, Spine1, Spine2: everything above turns with it, both arms and the gun, so the hands stay on the gun) and the arms add the muzzle's climb. At the hip the arms take more of it (no shoulder behind the butt); aimed, the trunk does (the butt in the shoulder, the head going with the cheek on the stock). The gun does not move in the hands; it settles slower than the pistol. A profile's joint degrees ADD down the chain (the wrist's total is the sum of its parents'). Stats are `var` (rule 1). A `SkeletonModifier3D` added after the aim layer and before the head turn (children of a skeleton run in order).

**Constants / tuning**
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `CHAIN` = `[ ["spine", "Spine", [""]], ["spine1", "Spine1", [""]], ["spine2", "Spine2", [""]], ["arm", "Arm", ["Right", "Left"]], ["forearm", "ForeArm", ["Right", "Left"]], ["hand", "Hand", ["Right", "Left"]], ]`

**Public vars**
- `var profiles: Dictionary = { "pistol": {"spine": 0.0, "spine1": 0.0, "spine2": 0.0, "arm": 1.5, "forearm": 3.0, "hand": 7.0, "rise_s": 0.035, "settle_s": 0.26, "gun_deg": 6.0, "gun_back": 0.012}, "shotgun:hip": {"spine": 1.5, "spine1": 2.0, "spine2": 2.5, "arm": 1.5, "forearm": 2.5, "hand": 4.0, "rise_s": 0.045, "settle_s": 0.4, "gun_deg": 0.0, "gun_back": 0.0}, "shotgun:aimed": {"spine": 2.0, "spine1": 3.0, "spine2": 4.0, "arm": 0.5, "forearm": 1.0, "hand": 2.0, "rise_s": 0.045, "settle_s": 0.45, "gun_deg": 0.0, "gun_back": 0.0}, }`

**Public API**
- `func setup(skeleton: Skeleton3D) -> bool:`
- `func profile_for(family: String, stance: String) -> String:`
- `func kick(axis_global: Vector3, profile: String = "pistol", scale: float = 1.0) -> void:`
- `func gun_kick_deg() -> float:`
- `func gun_kick_back() -> float:`
- `func envelope(t: float) -> float:`
- `func busy() -> bool:`
- `func envelope_now() -> float:`
- `func apply_to(skeleton: Skeleton3D, e: float) -> void:`

---

### `actor_turn_stance3d.gd`

extends `SkeletonModifier3D` · 171 lines

`godot/scripts/geometry/actor_turn_stance3d.gd`

> ActorTurnStance3D — the turn on the spot (`step_turn.gd`'s clips) of a figure that HOLDS something up: a gun at the hip or at the eye, a grenade ready to be thrown (Director, 2026-12-24). The clips step round from the idle's stand, and a stance is another one: the thrower stands side-on with a foot well ahead, the pistol's right foot is back. So the clip says what is DONE, not where: how far the hips and the chest have come round by now, and how much of its way each foot has gone. The stance does the same from where it stands, a foot planted for as long as the clip's is. It starts as the stance and ends as the stance turned, whichever that is, so a pose moved in Blender needs nothing here. What he aims at is seldom on one of the four ways he may face (D44): the rest of it, an eighth of a turn at most, is the body's own, on planted feet (`aim`). A `SkeletonModifier3D` right after the layers that hold the pose (children of a skeleton run in order). No `class_name`: a headless run reads a new one only after the editor has rescanned, so the user preloads this file.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `SIDES` = `["Left", "Right"]`
- `LEG` = `["UpLeg", "Leg", "Foot", "ToeBase"]`
- `TRUNK` = `["Spine", "Spine1", "Spine2"]`
- `FPS` = `24.0`
- `LEG_REACH` = `0.998`

**Public vars**
- `var closer: float = 0.4`
- `var hips_aim: float = 0.4`
- `var clip: Animation = null`
- `var t: float = 0.0`
- `var aim: float = 0.0`

**Public API**
- `func apply_to(skeleton: Skeleton3D) -> void:`

---

### `aim_sequence.gd`

extends `RefCounted` · 135 lines

`godot/scripts/geometry/aim_sequence.gd`

> AimSequence — the Director's timeline of a draw, read back as data for `ActorMesh3D` (MOVEMENT, 2026-11-10). He keys the draw and the aim along a timeline in Blender (`SEQ_<name>_<FIG>.blend`: idle, draw, in-between, aim); `pose_lab.py sequence` reads it back into `ASSETS/ANIMATIONS/sequences/<figure>/<name>.json` and one pose file per keyed frame. THE PATH IS THE TIMELINE: a frame is a weight, `(frame - first) / (last - first)`, the arms' stops are the keyed frames (`stops`, for `ActorAimPose3D`), and the pistol's placement and visibility and the coat's morph are sampled at every frame and read linearly between samples (`at()`). The raise lasts what the timeline lasts at its frame rate (`raise_seconds()`). No `class_name`: a headless run (the game-set tool, the gates) reads a new class_name only after the editor has rescanned, so the users preload this file (`AimSequenceRef`).

**Constants / tuning**
- `SEQUENCE_FILE` = `"res://ASSETS/ANIMATIONS/sequences/%s/%s.json"`
- `PISTOL_DRAW` = `"draw_pistol"`
- `THROW_OVERHAND` = `"throw_overhand"`
- `LONG_DRAW` = `"draw_shotgun"`

**Public vars**
- `var fps: float = 24.0`
- `var first: int = 1`
- `var last: int = 2`
- `var stops: Array = []`
- `var markers: Dictionary = {}`
- `var prop: String = "pistol"`

**Public API**
- `func load_file(figure: String, name: String) -> bool:`
- `func raise_seconds() -> float:`
- `func at(weight: float) -> Dictionary:`
- `func gun_bone() -> String:`
- `func shown_from() -> float:`
- `func marker_weight(name: String, fallback: float) -> float:`
- `func way_round(_weight: float) -> Animation:`

---

### `board3d_live.gd`

extends `Node3D` · 3748 lines

`godot/scripts/geometry/board3d_live.gd`

> Board3DLive — THE board: the voxel world as depth-tested 3D meshes under the 2D game. DIAG-21 (DEVICE_DIAGNOSTICS_MASTER_PLAN §15.7–§15.10) built this as a spike under `spikes/`; RENDER3D R3D-3 (2026-09-17) moved it here. Since R3D-END (2026-09-24/25) it is the ONLY board: the 2D `TileMapLayer` board was deleted (the last commit that builds it is `34881f81`) and `VoxelBoard` — the class that used to render it — holds only the state this file draws. It is built after a real map load. Actors, props, fog, the overlays and the HUD still draw in 2D, on top of it, until R3D-ACTORS / R3D-PROPS. WHAT IT READS: the `VoxelStore` (visible claims, glass state, decal state) and the registries the real load built (every Slice with its half thickness and material bands, every junction corner column, every floor, deep-floor and roof Slab), plus the light and soot cell planes `VoxelBoard` keeps. It reads, it never writes game state — and it never writes a tile (the R8 hook keeps it so). THE LOOK, and how it maps from the 2D lattice: - voxel (grid x, level, grid y) → world (x/8, (level − ground plane)/8, y/8), so a GU is one world unit and a storey one unit tall (the 30° camera's cube); - only the three faces the camera can see are emitted — top (+Y), SE (+X) and SW (+Z) — the same three `VoxelLightField.surface_factor()` names; - a material is `base_color × facade luminance` (MULTIPLY), sampled in world space at 16 texels per voxel with mirrored repeat; - LIGHT AND SOOT ARE PER CELL, NOT PER VERTEX. The fragment finds its own voxel from its world position and reads bucket and soot code from a `Texture2DArray` holding the cell planes, one layer per level, so faces merge by MATERIAL only and a soot or light change is a layer upload instead of a remesh (a remesh for colour changes cost ~240 ms on the Moto, §15.9); - the terms are applied in a fixed order: face tone × bucket luminance × per-face soot × floor depth dim, all in sRGB, the product decoded once (`BoardLook` owns the constants). ⚠️ NOT A PARITY CLAIM against the deleted 2D board: facade continuity is world-space (not per wall run), a true cube projects 19.6 px per level where the 2D sprites expect 20, and R3D-LOOK owns whatever else differs. Compare against the 2D board only from a worktree of `34881f81`.

**Signals**
- `signal view_changed(direction: String)`
- `signal remesh_committed()`
- `signal shot_touched(touched: Array)`

**Constants / tuning**
- `PickMathRef` = `preload("res://godot/scripts/geometry/pick_math.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `VERTICAL_SCALE_MATCHED` = `158.0 / 156.8`
- `FACADE_SPAN_VOXELS` = `Vector2(64.0, 32.0)`
- `DIR_STEP` = `[Vector3i(0, 1, 0), Vector3i(1, 0, 0), Vector3i(0, 0, 1), Vector3i(-1, 0, 0), Vector3i(0, 0, -1)]`
- `DIR_NORMAL` = `[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]`
- `ALL_DIRS` = `[Dir.TOP, Dir.SE, Dir.SW, Dir.NW, Dir.NE]`
- `VIEW_FACE_SLOTS` = `{ "N": Vector2i(1, 2), "E": Vector2i(2, 1), "S": Vector2i(1, 2), "W": Vector2i(2, 1), }`
- `VIEW_YAW_DEG` = `{"N": 0.0, "E": 90.0, "S": 180.0, "W": 270.0}`
- `OPAQUE_SHADER` = `"""`
- `DECAL_TAIL` = `"""`
- `GlassCrackMirror3DClass` = `preload("res://godot/scripts/geometry/glass_crack_mirror3d.gd")`
- `GlassVoxelFall3DRef` = `preload("res://godot/scripts/geometry/glass_voxel_fall3d.gd")`
- `ShardField3DRef` = `preload("res://godot/scripts/geometry/shard_field3d.gd")`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `DECAL_MATERIAL_ID` = `"__decals__"`
- `DECAL_LIFT_VOXELS` = `0.02`
- `FRESH_SUFFIX` = `"#fresh"`
- `SOLID_SUFFIX` = `"#solid"`
- `INVALID_PICK` = `Vector2i(-9999, -9999)`
- `OCC_BLOCK` = `4`
- `OCC_DASH_VOXELS` = `1.0`
- `OCC_FACE_DIRS` = `[Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]`
- `OCC_CAP_TOP` = `Color(0.36, 0.33, 0.56)`
- `GLASS_EDGE_SUFFIX` = `"#glass_edge"`
- `GLASS_EDGE_SORT_OFFSET` = `0.2`
- `CHUNK_SORT_STEP` = `1.0e-4`
- `DOME_SUFFIX` = `"#dome"`
- `GLASS_RIM_INK_PATH` = `"res://ASSETS/materials/glass/fracture_glass_blast_fine_0.png"`
- `RIM_DEEP` = `Vector2(0.12, 0.46)`
- `RIM_SHALLOW` = `Vector2(0.0, 0.08)`
- `RIM_POINTS` = `Vector2i(1, 2)`
- `RIM_SKEW_S` = `0.06`
- `RIM_SKEW_D` = `0.12`
- `RIM_CORNER` = `Vector2(0.45, 0.85)`
- `GLASS_CAP_VOXELS` = `2`
- `DENT_DIR_OF_CARVED_SIDE` = `{ Voxel.CarvedSide.TOP: Dir.TOP, Voxel.CarvedSide.LEFT: Dir.SW, Voxel.CarvedSide.RIGHT: Dir.SE, Voxel.CarvedSide.FACE_NW: Dir.NW, Voxel.CarvedSide.FACE_NE: Dir.NE, }`
- `DENT_MARGIN` = `0.12`
- `DENT_DEPTH` = `0.3`
- `DENT_RINGS` = `[[1.0, 0.0], [0.78, 0.16], [0.55, 0.56], [0.34, 0.92]]`
- `DENT_SQUARENESS` = `3.0`
- `GLASS_SHEEN_PATH` = `"res://ASSETS/materials/glass/glass_sheen.png"`

**Public vars**
- `var capture_yaw: float = NAN`
- `var fire_flicker: bool = false`
- `var last_occ_digest: int = 0`
- `var last_occ_canon: int = 0`
- `var occ_digest_on: bool = false`
- `var last_occ_usec: PackedInt64Array = PackedInt64Array([0, 0, 0, 0, 0, 0, 0])`
- `var cut_serial: int = 0`

**Public API**
- `func build(room: Node, cell_to_world: Callable) -> void:`
- `func ground_point(point_2d: Vector2) -> Vector3:`
- `func stand_height(p: Vector3, actor: Node = null) -> float:`
- `func ceiling_above(p: Vector3) -> float:`
- `func register_soft_sheet(sheet: Node3D) -> void:`
- `func sheet_reveal_state(sheet: SoftSheet3D) -> void:`
- `func voxel_face_point(grid_pos: Vector2i, level: int, normal: Vector3) -> Vector3:`
- `func particle_pair(world_point: Vector3) -> Array[Vector2]:`
- `func particle_origin(world_pos: Vector2, floor_pos: Vector2) -> Vector3:`
- `func lift_pair_of_global(p: Vector3) -> Array:`
- `func ground_affine() -> Transform2D:`
- `func ground_level() -> int:`
- `func ground_origin() -> Vector2:`
- `func pick_ground(screen_pos: Vector2) -> Vector3:`
- `func pick_cell(screen_pos: Vector2) -> Vector2i:`
- `func screen_of_world(p: Vector3) -> Vector2:`
- `func cell_screen_center(cell: Vector2i) -> Vector2:`
- `func lattice_delta(screen_delta: Vector2) -> Vector2:`
- `func camera_basis() -> Basis:`
- `func screen_of(world: Vector3) -> Vector2:`
- `func canvas_point(world: Vector3, item: CanvasItem) -> Vector2:`
- `func lattice_basis() -> Basis:`
- `func px_per_unit() -> float:`
- `func finish_occ_digests() -> void:`
- `func on_occlusion(occ_set) -> void:`
- `func cut_shows(points: PackedVector3Array) -> bool:`
- `func register_prop_light_material(mat: ShaderMaterial) -> void:`
- `func register_overlay_material(mat: ShaderMaterial) -> void:`
- `func unregister_overlay_material(mat: ShaderMaterial) -> void:`
- `func unregister_prop_light_material(mat: ShaderMaterial) -> void:`
- `func set_aim_dome(params: Dictionary) -> void:`
- `func warm_aim_dome(frames: int) -> void:`
- `func refresh_prop_shadows(force: bool = false, only_gus: Dictionary = {}) -> void:`
- `func mesh_prop_position(id: String) -> Variant:`
- `func spawn_prop_fragments(sim: PropFragmentSim, zone_materials: Array, rubble: bool = false) -> PropFragments3D:`
- `func spawn_prop_pile(records: Array, y0: float, zone_materials: Array, division: int = 1, rubble: bool = false) -> PropFragments3D:`
- `func running_prop_fragments() -> Array:`
- `func remove_mesh_prop(id: String) -> void:`
- `func on_blast_commit(delta) -> void:`
- `func remesh_pending() -> bool:`
- `func glass_fall_materials(material: int) -> Array:`
- `func geometry_root_transform() -> Transform3D:`
- `func geometry_root() -> Node3D:`
- `func store_material_of(claim: int) -> int:`
- `func voxel_centre_local(x: int, y: int, level: int) -> Vector3:`
- `func fresh_lift_textured(material_id: String = "wood") -> float:`
- `func fresh_lift() -> float:`
- `func face_shade(x: int, y: int, level: int, x_normal: bool, with_soot: bool = true) -> float:`
- `func top_shade(x: int, y: int, level: int, soot_amount: float = 1.0) -> float:`
- `func on_shot_commit(touched: Array) -> void:`
- `func sync_soot_levels(levels: Dictionary, reason: String) -> void:`
- `func on_blast_soot(extra_levels: Dictionary = {}) -> void:`
- `func on_blast_light(delta) -> void:`
- `func material_facade_texture(material_id: String) -> Texture2D:`
- `func material_surface_texture(material_id: String) -> Texture2D:`
- `func surface_macro_texture() -> Texture2D:`
- `func set_view(direction: String) -> void:`

---

### `board_look.gd`

`class_name BoardLook` · extends `RefCounted` · 169 lines

`godot/scripts/geometry/board_look.gd`

> BoardLook — the one owner of the board's look constants (R3D-9, 2026-09-24). Until now the same numbers lived in three places: the 2D face shader's uniform defaults, `Board3DLive`'s fallbacks, and (for the light ladder) `VoxelBoard`. The 3D board read them by asking the 2D renderer's ground layer for its `ShaderMaterial`, which made the 3D board depend on a node the 3D path is meant to outlive. Now both boards read this; the 2D face shader gets these values pushed as uniforms until R3D-END deletes it, and `board_look_selftest` parses the shader's defaults so a change there cannot drift from here.

**Constants / tuning**
- `SOOT_FACE_MULT` = `[0.38, 0.60, 0.76, 0.90]`
- `SOOT_CHAR_MIN` = `0.10`
- `SOOT_CHAR_MAX` = `0.30`
- `FACE_TONE` = `[1.0, 0.975, 0.945]`
- `GRADE_SATURATION` = `1.0`
- `GRADE_CONTRAST` = `1.0`
- `GRADE_LIFT` = `0.0`
- `AIM_DOME_INCLUDE` = `"#include \"res://godot/shaders/aim_dome3d_world.gdshaderinc\"\n"`
- `AIM_DOME_CALL` = `"	ALBEDO = aim_dome_apply(ALBEDO, (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]) * 0.5);\n"`
- `AIM_DOME_CALL_BOARD` = `"	ALBEDO = aim_dome_apply(ALBEDO, v_world, normalize(v_normal), VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]) * 0.5);\n"`

---

### `bowl_throw.gd`

extends `"res://godot/scripts/geometry/kneel_draw.gd"` · 173 lines

`godot/scripts/geometry/bowl_throw.gd`

> BowlThrow: the grenade bowled low, on his feet (MOVEMENT §11.6 step 7; Director, 2026-11-12: *"Lance baixo e rola"*; 2026-11-16: *"somente em pé"*). As the overhand one up to its cocked pose, so that he may go from one to the other with the grenade ready; from there the arm comes down beside him and waits (`low`), goes back, and swings past his knee as his left foot steps out: he lets go low and ahead of him, and comes back up a foot at a time. No timeline of its own: keys in code, a pose a frame, as `KneelDraw.throw_of`. No `class_name`, as `AimSequence`: preload it.

**Constants / tuning**
- `COCKED` = `9`
- `LOW` = `18`
- `BACK` = `24`
- `RELEASE` = `30`
- `FOLLOW` = `33`
- `HOME` = `44`
- `LAST` = `45`
- `HIPS` = `[[18.0, Vector3.ZERO], [24.0, Vector3(0.0, -0.05, 0.02)], [29.5, Vector3(0.0, -0.135, 0.16)], [33.0, Vector3(0.0, -0.135, 0.175)], [40.0, Vector3(0.0, -0.025, 0.03)], [44.0, Vector3.ZERO]]`
- `STEP` = `Vector2(0.05, 0.32)`
- `KNEE_OUT` = `0.25`
- `LEFT_OUT` = `Vector2(20.0, 27.5)`
- `LEFT_HOME` = `Vector2(34.0, 39.5)`
- `RIGHT_HOME` = `Vector2(39.5, 44.0)`
- `LIFT` = `0.045`
- `HEEL` = `[[23.0, 0.0], [29.0, 44.0], [33.0, 50.0], [39.0, 8.0], [40.0, 0.0]]`
- `PELVIS` = `[[18.0, 0.0], [24.0, 6.0], [30.0, 24.0], [33.0, 24.0], [42.0, 0.0]]`
- `SQUARE` = `[[18.0, 40.0], [24.0, 34.0], [30.0, 52.0], [33.0, 56.0]]`
- `TRUNK_AT` = `[[18.0, Vector3(8.0, -4.0, 6.0)], [24.0, Vector3(22.0, -20.0, 9.0)], [30.0, Vector3(38.0, -4.0, 9.0)], [33.0, Vector3(30.0, 6.0, 6.0)], [44.0, Vector3.ZERO]]`
- `ARM` = `[[18.0, Vector3(14.0, -0.4, 0.9)], [24.0, Vector3(66.0, -0.38, 0.97)], [27.5, Vector3(8.0, -0.42, 0.98)], [30.0, Vector3(-20.0, -0.26, 0.98)], [33.0, Vector3(-78.0, -0.04, 0.95)]]`
- `PALM_AT` = `[[18.0, Vector3(1.0, 0.0, 0.3)], [24.0, Vector3(0.7, -0.3, 0.6)], [30.0, Vector3(0.15, 0.4, 1.0)], [33.0, Vector3(0.1, 1.0, -0.2)]]`
- `ELBOW_AT` = `[[18.0, Vector3(-0.5, 0.0, -1.0)], [24.0, Vector3(-0.6, 0.6, -0.6)], [30.0, Vector3(-0.6, -0.4, -1.0)], [33.0, Vector3(-0.6, -1.0, 0.0)]]`
- `OTHER_ARM` = `[[18.0, Vector3(0.3, -0.95, 0.12)], [24.0, Vector3(0.45, -0.65, 0.6)], [30.0, Vector3(0.75, -0.6, -0.2)], [33.0, Vector3(0.7, -0.65, -0.35)]]`
- `OTHER_REACH` = `[[18.0, 0.92], [24.0, 0.86], [30.0, 0.9], [33.0, 0.9]]`

**Public API**
- `func at(weight: float) -> Dictionary:`

---

### `circle_field3d.gd`

`class_name CircleField3D` · extends `"res://godot/scripts/geometry/quad_field3d.gd"` · 41 lines

`godot/scripts/geometry/circle_field3d.gd`

> CircleField3D — many camera-facing discs on the 3D board, in ONE draw call, depth-tested. RENDER3D R3D-4e-1. The 3D twin of `CircleField` (PERF-P7b): the same clients, the same begin/push/flush/clear frame, but each disc has a WORLD position (`ParticleMath`), so a wall in front of it hides it. Built on `QuadField3D` (R3D-4e-3): the disc is a quad whose shader discards outside the unit circle and feathers the rim — a frame ships only a transform and a colour per instance, exactly as the 2D field does with its circle fan, and a quad is four vertices where the fan was 192. `QuadField3D`'s header carries the `custom_aabb` and draw-order warnings that apply here too.

**Constants / tuning**
- `SHADER_MIX` = `"res://godot/shaders/particle_disc3d.gdshader"`
- `SHADER_ADD` = `"res://godot/shaders/particle_disc3d_add.gdshader"`

**Public API**
- `func attach(parent: Node3D, additive: bool, feather: float = 0.0, priority: int = 0) -> void:`
- `func push(anchor_3d: Vector3, anchor_2d: Vector2, pos_2d: Vector2, radius_px: float, color: Color) -> void:`

---

### `cloth_flaps3d.gd`

`class_name ClothFlaps3D` · extends `Node3D` · 159 lines

`godot/scripts/geometry/cloth_flaps3d.gd`

> ClothFlaps3D — the ragged flaps a blast leaves around the hole of a cloth roof: they are thrown UP with the explosion and then fall back, ending as tabs that hang from the rim (ROOF_MASTER_PLAN v0.30, Director 2026-10-16: "as bordas irregulares sobem no momento da explosão, e em seguida caem"). A flap is a strip of `SEGMENTS` quads hinged at one point of the hole's rim, pointing into the hole. Its pose is a function of time only (rise, fall, a damped bounce, then hang); ONE `ImmediateMesh` rebuilt each frame draws all of them in one call, for as long as any flap moves (a second or two). If the roof is let go (`follow`), each hinge rides the falling cloth (`SoftSheet3D.sample`) instead of the roof plane, and the flaps keep moving until it settles.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/cloth_flap3d.gdshader"`
- `SEGMENTS` = `5`
- `TIP_TAPER` = `0.92`
- `HEAT_SECONDS` = `3.5`
- `RISE_ANGLE` = `deg_to_rad(68.0)`
- `HANG_ANGLE` = `deg_to_rad(-78.0)`
- `CURL` = `-0.6`

**Public API**
- `func add_flaps(flaps: Array, facade: Texture2D) -> void:`
- `func follow(sheet: SoftSheet3D) -> void:`

---

### `coat_emblem.gd`

`class_name CoatEmblem` · 70 lines

`godot/scripts/geometry/coat_emblem.gd`

> CoatEmblem — the coat's emblem as DATA (ACTOR D95, 2026-11-02): the mesh carries only a zone (UV2 + COLOR.b, `tripo_coat_push.py`); the logo is `emblem_<id>.png`, resolved here through the facades' tier ladder — user `user://textures/emblems/` over default `res://ASSETS/emblems/` over none (one loud log line, a plain coat) — and handed to the coat's shader (`actor_coat3d.gdshader`). A user file is local: its owner sees it, nobody else (the server's item is what others see, `COSMETICS`). Never "decal" in a name: that is the DAMAGE decals' word (`check_decal.py`).

**Constants / tuning**
- `FOLDER` = `"emblems"`
- `DEFAULT_DIR` = `"res://ASSETS/"`
- `ZONE_ASPECT` = `1.5405`
- `KEPT_WIDTH` = `256`

---

### `coat_push3d.gd`

`class_name CoatPush3D` · extends `SkeletonModifier3D` · 122 lines

`godot/scripts/geometry/coat_push3d.gd`

> CoatPush3D — the legs push the coat (ACTOR D94, 2026-11-01): feeds `coat_push.gdshaderinc` its capsules every frame. A `SkeletonModifier3D` for the same reason as `ActorHeadTurn3D`: it reads the skeleton AFTER the AnimationPlayer has posed it this frame. It writes no bone: the shader moves the coat's vertices (each one along the direction baked into the model, to the far side of the leg capsules its ray crosses), so the pose is a function of the current pose alone, with no state a yaw snap of the grid could whip. The maths and the why are in `tools/asset_generation/tripo/coat_push.py`; `tripo_coat_push.py` bakes the vertex data and the capsule radii (the coat's `coat_push` property, which arrives as `extras` metadata) into the Agent. It also tells the pieces worn under the coat where the shins are (`under_ankles`, `under_knees` of `actor_mesh3d.gdshader`). Use: `CoatPush3D.attach(skeleton, coat, under)`, `coat` being the figure's `Outfit_Coat` MeshInstance3D; its material must be a ShaderMaterial of a shader that includes `coat_push.gdshaderinc` (`actor_mesh3d.gdshader` does), one material per figure (the capsules are per figure).

**Constants / tuning**
- `MIXAMO_PREFIXES` = `["mixamorig:", "mixamorig_", ""]`
- `LEG` = `[["UpLeg", "Leg", "r_thigh"], ["Leg", "Foot", "r_shin"], ["Foot", "ToeBase", "r_foot"]]`
- `SIDES` = `["Left", "Right"]`
- `SHINS` = `[1, 4]`
- `CULL_MARGIN_M` = `0.4`

---

### `control3d.gd`

extends `PropMesh3D` · 75 lines

`godot/scripts/geometry/control3d.gd`

> Control3D: a lever, a valve or a terminal (`ControlScene.KINDS`), or the locked door (`LockScene`), its model in two parts, `Fixed` and the `Moving` one he turns, which a terminal has not (`tools/asset_generation/items/controls.py`). Lit as any prop of the board's, its colours from our materials and paints. Its origin is where the model's is, +Z towards whoever uses it; metres, scaled by who puts it up. No `class_name`: preload it.

**Constants / tuning**
- `ControlSceneRef` = `preload("res://godot/scripts/geometry/control_scene.gd")`
- `MODEL` = `"res://ASSETS/props/controls/%s.glb"`
- `SURFACES` = `{"body": "painted_metal@bone_white", "dark": "steel_dark", "bolt": "steel_dark", "steel": "metal", "grip": "painted_metal@signal_red", "warn": "painted_metal@safety_yellow", "wheel": "painted_metal@signal_red", "pipe": "painted_metal@olive_drab", "pipe_dark": "steel_dark", "screen": "painted_metal@bone_white", "door": "painted_metal@olive_drab", "lamp_red": "painted_metal@signal_red", "lamp_green": "painted_metal@olive_drab"}`
- `SHINES` = `{"text": Color(1.0, 0.62, 0.14), "hole": Color(0.015, 0.015, 0.02)}`

**Public vars**
- `var kind: String = ""`
- `var cell := Vector2i.ZERO`
- `var step := Vector2i.ZERO`
- `var edge: float = INF`
- `var thrown: bool = false`

**Public API**
- `func setup_kind(board: Node3D, id: String) -> bool:`
- `func is_wheel() -> bool:`
- `func turn_to(angle: float) -> void:`
- `func leave_at(angle: float) -> void:`

---

### `control_scene.gd`

extends `RefCounted` · 419 lines

`godot/scripts/geometry/control_scene.gd`

> ControlScene: a figure on his feet works a lever, a valve or a terminal (MOVEMENT §11.3's I2, I3 and I4): one or both hands close on a grip, the grip goes round its axis, and they go with it. A lever is one sweep; a wheel is several, the hands letting go to take it again between them. A terminal's hands hold nothing: they go over its keys, a burst of them at a time, and he looks up at the screen between two. He goes as near as it asks, leans as far as his arms need, and ends as he began, on his feet. Pure: a skeleton, how he stands, a kind (KINDS) and where the thing is in, one animation out. It draws nothing and moves nobody; `ControlUse` plays it and turns the thing by `angle_at()`. Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `LEFT` = `0`
- `RIGHT` = `1`
- `KINDS` = `{ "lever_floor": {"pivot": Vector3(0.0, 0.13, 0.0), "axis": Vector3.RIGHT, "from": -6.0, "to": 16.0, "rides": true, "thick": 0.021, "stands": 0.28, "sweeps": 1, "sweep_s": 0.75, "again_s": 0.0, "sway": Vector2(0.06, -0.045), "sink": 0.055, "front": 0.14, "hands": [[RIGHT, Vector3(0.0, 1.20, 0.0), Vector3.LEFT, Vector3.LEFT, Vector3.FORWARD, Vector3.FORWARD], [LEFT, Vector3(0.0, 1.08, 0.0), Vector3.RIGHT, Vector3.RIGHT, Vector3.FORWARD, Vector3.FORWARD]]}, "lever_wall": {"pivot": Vector3(0.0, 0.0, 0.05), "axis": Vector3.RIGHT, "from": -48.0, "to": 42.0, "rides": false, "thick": 0.019, "stands": 0.28, "sweeps": 1, "sweep_s": 0.55, "again_s": 0.0, "sway": Vector2(0.0, 0.0), "sink": 0.03, "front": 0.0, "hands": [[RIGHT, Vector3(0.0, 0.0, 0.29), Vector3(0.0, -0.75, -0.66), Vector3(0.0, -1.0, -0.1), Vector3(0.0, 0.66, -0.75), Vector3(0.0, 0.1, -1.0)]]}, "lever_panel": {"pivot": Vector3(0.0, 0.06, 0.02), "axis": Vector3.RIGHT, "from": 28.0, "to": -28.0, "rides": false, "thick": 0.019, "stands": 0.10, "sweeps": 1, "sweep_s": 0.6, "again_s": 0.0, "sway": Vector2(0.0, 0.015), "sink": 0.05, "front": 0.0, "hands": [[RIGHT, Vector3(0.0, 0.285, 0.02), Vector3(0.0, -1.0, -0.15), Vector3(0.0, -1.0, -0.15), Vector3(0.0, -0.15, -1.0), Vector3(0.0, -0.15, -1.0)]]}, "valve_wall": {"pivot": Vector3(0.0, 0.0, 0.25), "axis": Vector3.BACK, "from": 0.0, "to": 72.0, "rides": true, "thick": 0.0145, "stands": 0.29, "sweeps": 3, "sweep_s": 0.62, "again_s": 0.5, "sway": Vector2.ZERO, "sink": 0.02, "front": 0.0, "wheel": 0.19, "at": Vector2(-36.0, 144.0)}, "valve_pipe": {"pivot": Vector3(0.0, 1.12, 0.0), "axis": Vector3.UP, "from": 0.0, "to": 60.0, "rides": true, "thick": 0.0145, "stands": 0.27, "sweeps": 3, "sweep_s": 0.66, "again_s": 0.5, "sway": Vector2.ZERO, "sink": 0.045, "front": 0.13, "wheel": 0.20, "at": Vector2(-78.0, 198.0)}, "terminal": {"pivot": Vector3.ZERO, "axis": Vector3.RIGHT, "from": 0.0, "to": 0.0, "rides": false, "thick": 0.0, "stands": 0.10, "sweeps": 3, "sweep_s": 1.5, "again_s": 0.55, "sway": Vector2.ZERO, "sink": 0.012, "front": 0.0, "keys": 0.034, "screen": Vector3(0.0, 0.35, 0.0), "hands": [[RIGHT, Vector3(0.085, 0.235, 0.125), Vector3(-0.1, -1.0, -0.1), Vector3(-0.1, -1.0, -0.1), Vector3(-0.22, -0.2, -1.0), Vector3(-0.22, -0.2, -1.0)], [LEFT, Vector3(-0.085, 0.235, 0.125), Vector3(0.1, -1.0, -0.1), Vector3(0.1, -1.0, -0.1), Vector3(0.22, -0.2, -1.0), Vector3(0.22, -0.2, -1.0)]]}, }`
- `REACH` = `Vector2(-0.12, 0.42)`
- `ONTO` = `Vector2(0.28, 0.50)`
- `CLOSE` = `Vector2(0.44, 0.60)`
- `BEGINS` = `0.62`
- `OPENS` = `0.06`
- `OPEN_S` = `0.16`
- `OFF_S` = `0.56`
- `KNEE_OFF_S` = `0.72`
- `KNEE_S` = `0.27`
- `SOONER` = `0.14`
- `STEP_S` = `0.375`
- `FOOT` = `0.3`
- `STEP_MOST` = `0.62`
- `BOTH_FROM` = `0.14`
- `BEHIND` = `0.10`
- `TOES_CLEAR` = `0.045`
- `GOES_WITH` = `0.85`
- `LIFT` = `0.03`
- `NEAR` = `0.115`
- `PELVIS` = `0.35`
- `LEAN_MOST` = `0.9`
- `OFF_HEEL` = `0.06`
- `KNEE_ELBOW` = `Vector3(0.20, -0.20, -0.02)`
- `ROUND_SHOULDER` = `Vector3(0.04, -0.02, 0.11)`
- `KNEE_SHORT` = `0.012`
- `EASY` = `0.92`
- `OVER_PALM` = `0.011`
- `SHORT_OF` = `Vector2(0.035, 0.03)`
- `AWAY` = `0.045`
- `OPEN` = `0.05`
- `GRASP` = `0.80`
- `ELBOW` = `Vector3(0.15, -0.16, -0.10)`
- `TWIST` = `0.14`
- `HEAD_MOST` = `0.5`
- `KEY_S` = `0.19`
- `KEY_DOWN` = `0.016`
- `KEY_UP` = `0.010`
- `CURLED` = `Vector2(0.30, 0.16)`
- `GOES_TO` = `[Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.5, 1.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, -1.0), Vector2(-0.5, 0.0)]`
- `TURNS_AWAY` = `0.06`

**Public vars**
- `var error: String = ""`
- `var short: float = 0.0`

**Public API**
- `func write(skeleton: Skeleton3D, stand: Animation, kind: String, at: Transform3D, edge: float, back: bool, path: NodePath, upright: Animation = null) -> Animation:`
- `func length() -> float:`
- `func angle_at(t: float) -> float:`

---

### `cover_hands.gd`

extends `RefCounted` · 132 lines

`godot/scripts/geometry/cover_hands.gd`

> CoverHands: where his hands are behind a cover while he aims at nothing (MOVEMENT §11.10; the Director's sheets "unnarmed" and "stealth", 2026-12-26). Empty, one steadies him, on the wall, on the face of a low cover or on his forward knee, and the other is at his chest or hangs. A short weapon that goes with him low in both (`ActorPose.weapon_low`) stays low, by his knee when he kneels at a wall's end (`low_hand`), and is by his face, the muzzle up, behind a low cover and as he looks round an end (`ActorCoverStance3D` brings it there). Every function takes a whole body as the cover's layer has it, in the cover's frame (+Z the way to the wall, +X his left when he faces it, the 1 m figure's lengths): `rots`, bone -> local rotation with the Hips' as that frame sees it, and `offset`, the Hips from their rest. It writes the arms of `rots`, `w` of the way from what they are. No `class_name`: preload it.

**Constants / tuning**
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FINGERS` = `["Index", "Middle", "Ring", "Pinky"]`
- `PALM` = `0.037`
- `HAND` = `0.13`
- `OPEN` = `0.8`
- `LOOSE` = `[48.0, 58.0, 38.0]`
- `HANG` = `Vector3(-0.072, -0.035, 0.05)`

---

### `cover_shields3d.gd`

extends `Node3D` · 149 lines

`godot/scripts/geometry/cover_shields3d.gd`

> CoverShields3D: the shields that float in front of what covers an actor, on every GU of the move perimeter (Director, 2026-12-26: *"o efeito visual dos escudos flutuando na frente das paredes, como no X-COM, dentro do perímetro de movimentação"*). A whole shield is full cover, one half filled is half cover (`CoverQuery.Kind`). `MovementOverlay` owns it and hands it the cells it draws; what covers each is asked of the board (`Room.cover_reader`) a few cells a frame, nearest first, and kept until the world changes. No `class_name`: preload it.

**Constants / tuning**
- `CoverQueryRef` = `preload("res://godot/scripts/world/cover_query.gd")`
- `SHADER` = `preload("res://godot/shaders/cover_shield3d.gdshader")`
- `BUDGET_US` = `1000`
- `OFF_CENTRE` = `0.33`
- `HEIGHT` = `0.5`
- `SIZE` = `0.44`
- `THICK` = `0.10`
- `EDGE_LIT` = `0.8`
- `EDGE_DARK` = `0.5`
- `RIM` = `0.12`
- `RIM_ALPHA` = `0.95`
- `FILL_ALPHA` = `0.62`
- `EMPTY_ALPHA` = `0.12`
- `OUTLINE` = `[Vector2(0.0, 0.5), Vector2(0.18, 0.43), Vector2(0.4, 0.38), Vector2(0.4, 0.05), Vector2(0.34, -0.17), Vector2(0.2, -0.36), Vector2(0.0, -0.5)]`

**Public API**
- `func show_on(cells: Array[Vector2i], centre: Vector2i, color: Color, reader: Callable, revision: int) -> void:`
- `func count(kind: int) -> int:`
- `func busy() -> bool:`

---

### `device_scene.gd`

extends `RefCounted` · 390 lines

`godot/scripts/geometry/device_scene.gd`

> DeviceScene: a figure on his feet takes a small device out, uses it and puts it away (MOVEMENT §11.3's H6 and H7): pointed with his arm out (a remote, a spray can), pressed at his chest (a detonator), at his ear (a phone), at his mouth (a radio), or in both hands at his belly (a drone's controller). One scene for all of them: `KINDS` has what each one differs in. On his feet, or as he is (`In`): on one knee, or at a cover, his hips and legs as they were. Out of the pocket at his hip, or out of the pack when he has it on, as what he picks up goes into it (`PickScene`). His feet do not leave their place. Pure, as `PickScene`: a skeleton and how he stands in, one animation out. `DeviceUse` plays it. Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `PickSceneRef` = `preload("res://godot/scripts/geometry/pick_scene.gd")`
- `HandGripRef` = `preload("res://godot/scripts/geometry/hand_grip.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `LEFT` = `0`
- `RIGHT` = `1`
- `METRE` = `1.0 / 1.96`
- `KINDS` = `{ "remote": {"aim": Vector3(0.10, 0.02, 1.0), "fingers": Vector3(0.52, 0.0, 0.85), "palm": Vector3(0.15, 1.0, 0.0), "elbow": Vector3(-0.10, -0.25, 0.0), "hold": "lies", "size": Vector3(0.05, 0.18, 0.02), "in_hand": Vector2(0.070, 0.0), "presses": ["Thumb", "face"], "use": 1.5, "press": [[0.35, 0.22], [0.80, 0.22]], "looks": [[0.0, 0.0]], "twist": 0.22}, "spray": {"aim": Vector3(0.12, 0.42, 1.0), "fingers": Vector3(0.12, 0.20, 1.0), "palm": Vector3(1.0, 0.0, -0.1), "elbow": Vector3(-0.14, -0.22, 0.0), "hold": "bar", "round": true, "size": Vector3(0.065, 0.20, 0.065), "in_hand": Vector2(0.030, -0.042), "presses": ["Index", "top"], "use": 2.5, "press": [[0.30, 1.75]], "looks": [[0.0, -0.18]], "twist": 0.22, "sweep": 0.16}, "detonator": {"from": 3, "at": Vector3(-0.045, 0.0, 0.185), "fingers": Vector3(0.92, 0.12, 0.25), "palm": Vector3(0.25, 0.0, -1.0), "elbow": Vector3(-0.16, -0.22, -0.02), "hold": "bar", "size": Vector3(0.035, 0.13, 0.035), "lean": 16.0, "in_hand": Vector2(0.048, -0.018), "presses": ["Thumb", "top"], "use": 2.3, "press": [[1.45, 0.35]], "looks": [[0.0, 0.42], [0.85, 0.42], [1.20, 0.0]], "twist": 0.0}, "phone": {"from": 5, "middle": Vector3(-0.069, -0.008, 0.036), "fingers": Vector3(0.08, 0.95, 0.20), "palm": Vector3(1.0, -0.10, 0.10), "elbow": Vector3(-0.17, -0.24, 0.04), "hold": "lies", "size": Vector3(0.07, 0.15, 0.010), "in_hand": Vector2(0.070, -0.018), "presses": ["Thumb", "edge"], "use": 3.8, "press": [], "looks": [[0.0, 0.0], [1.2, 0.0], [1.45, 0.10], [1.7, 0.0], [1.95, 0.08], [2.2, 0.0]], "tilt": 0.14, "twist": 0.0, "by_chest": true}, "radio": {"from": 5, "at": Vector3(-0.030, -0.034, 0.150), "fingers": Vector3(0.90, 0.15, 0.15), "palm": Vector3(0.20, 0.05, -1.0), "elbow": Vector3(-0.18, -0.22, 0.04), "hold": "bar", "size": Vector3(0.055, 0.15, 0.035), "lean": 16.0, "in_hand": Vector2(0.054, -0.018), "presses": ["Thumb", "side"], "use": 2.8, "press": [[0.20, 1.50]], "looks": [[0.0, 0.10], [1.6, 0.10], [2.0, 0.0]], "tilt": 0.05, "twist": 0.0}, "drone": {"from": 0, "middle": Vector3(0.0, 0.165, 0.235), "fingers": Vector3(0.0, 0.40, 1.0), "palm": Vector3(0.72, 0.70, 0.0), "elbow": Vector3(-0.15, -0.25, -0.08), "hold": "both", "size": Vector3(0.19, 0.11, 0.04), "in_hand": Vector2(0.030, 0.0), "presses": ["Thumb", "face"], "use": 4.2, "press": [[0.40, 0.45], [1.10, 0.30], [1.75, 0.60], [2.75, 0.35], [3.30, 0.45]], "looks": [[0.0, 0.50], [1.9, 0.50], [2.2, 0.05], [2.7, 0.05], [3.0, 0.50]], "twist": 0.0}, }`
- `TO_POCKET` = `Vector2(0.0, 0.42)`
- `TAKES` = `Vector2(0.38, 0.50)`
- `BRINGS` = `Vector2(0.48, 1.05)`
- `OUT_S` = `1.05`
- `AWAY_S` = `1.02`
- `PACK_S` = `PickSceneRef.DOWN_AGAIN.y`
- `BY_CHEST_S` = `0.50`
- `LOWER_S` = `0.40`
- `SECOND` = `Vector2(-0.38, 0.06)`
- `EASY` = `0.93`
- `ACROSS` = `32.0`
- `EDGE` = `45.0`
- `RAISED` = `0.004`
- `SWAY` = `0.012`
- `ASIDE` = `-1.25`
- `ASIDE_TRUNK` = `0.40`
- `ASIDE_HEAD` = `0.45`
- `OFF_COVER` = `0.045`

**Public vars**
- `var error: String = ""`
- `var short: float = 0.0`
- `var up_in_hand: float = 0.0`
- `var keys: Array[Transform3D] = []`
- `var grips: Array = [null, null]`
- `var held := Transform3D.IDENTITY`

**Public API**
- `func write(skeleton: Skeleton3D, stand: Animation, kind: String, path: NodePath, pack: Array[Animation] = [], where: In = null) -> Animation:`
- `func length() -> float:`
- `func moments() -> Vector2:`

---

### `dropped_weapons3d.gd`

`class_name DroppedWeapons3D` · extends `Node3D` · 138 lines

`godot/scripts/geometry/dropped_weapons3d.gd`

> DroppedWeapons3D — the weapons that left a hand and lie on the floor (ENEMIES §12.16, 2026-12-23): the gun of a man knocked out falls beside him, one the club struck flies to the side. One per board, a child of it (board-local space, as `ShellCasings3D`), made on the first drop (`of()`). The gun is the very model that was in the hand: it goes from where it was, tumbling, to a point chosen beforehand (a cell with room for it), hops once and lies on its flattest side on what is under it (`stand_height`). Each is remembered by the cell it lies in (`at`) until somebody takes it (`take`): who may, and what he gives up for it, is GAMEPLAY's. They live as long as the board (not in the checkpoint yet, like the men knocked out).

**Constants / tuning**
- `NODE_NAME` = `"DroppedWeapons"`

**Public vars**
- `var gravity: float = 9.0`
- `var toss_up: float = 1.1`
- `var hop_height: float = 0.05`
- `var hop_s: float = 0.2`
- `var hop_slide: float = 0.08`

**Public API**
- `func drop(gun: Node3D, weapon_id: String, cell: Vector2i, to: Vector3, along: Vector3 = Vector3.ZERO) -> void:`
- `func at(cell: Vector2i) -> PackedStringArray:`
- `func take(cell: Vector2i) -> String:`

---

### `edge.gd`

`class_name Edge` · 190 lines

`godot/scripts/geometry/edge.gd`

> Geometry Module — Edge: logical wall between two adjacent Gameplay Units Canonical identity model: anchor = lexicographically smaller cell; face_a ∈ {SE, SW}

**Public vars**
- `var id: String`
- `var gu_a: Vector2i`
- `var gu_b: Vector2i`
- `var face_a: int`
- `var face_b: int`
- `var storey_count: int`
- `var start_storey: int`
- `var material: String`
- `var slice_a_id: String = ""`
- `var slice_b_id: String = ""`
- `var material_bands: Dictionary = {}`
- `var glass_class: int = GlassMaterials.CLASS_UNSET`
- `var occupied_sides: int = OccupiedSides.BOTH`

**Public API**
- `func has_material_bands() -> bool:`
- `func material_at(rel_level: int) -> String:`
- `func set_occupied_gu(gu_cell: Vector2i) -> bool:`
- `func occupied_gu() -> Vector2i:`
- `func occupies_cell(gu_cell: Vector2i) -> bool:`
- `func occupies_a() -> bool:`
- `func occupies_b() -> bool:`
- `func is_half_thickness() -> bool:`

---

### `edge_extractor.gd`

`class_name EdgeExtractor` · 265 lines

`godot/scripts/geometry/edge_extractor.gd`

> Geometry Module — Edge Extractor: converts compiled map to Edge objects Ported from legacy geometry system; refined by SLICE-02 refactor (docs/history/)

**Constants / tuning**
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `MaterialRowsRef` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `THIN_MATERIALS` = `["cardboard", "fabric", "plywood"]`
- `_EDGE_BY_SUFFIX` = `{ "NW": Face.NW,  ## (-1, 0) "NE": Face.NE,  ## (0, -1) "SE": Face.SE,  ## (+1, 0) "SW": Face.SW,  ## (0, +1) }`

---

### `edge_registry.gd`

`class_name EdgeRegistry` · 194 lines

`godot/scripts/geometry/edge_registry.gd`

> Geometry Module — Edge Registry: single source of truth linking model Port from voxel_registry.gd with edge tracking

**Public API**
- `func register_edge(edge: Edge) -> void:`
- `func register_slice(slice: Slice) -> void:`
- `func get_edge(id: String) -> Edge:`
- `func get_slice(id: String) -> Slice:`
- `func slices_of_edge(edge_id: String) -> Array:`
- `func sibling_slice(slice_id: String) -> Slice:`
- `func edges_touching_gu(gu: Vector2i) -> Array:`
- `func all_edges() -> Array:`
- `func all_slices() -> Array:`
- `func glass_edge_keys() -> Dictionary:`
- `func holds_who_leans(gu: Vector2i, beyond: Vector2i) -> bool:`
- `func glass_stop_edge_keys() -> Dictionary:`
- `func dirty_slices() -> Array:`
- `func clear() -> void:`
- `func is_empty() -> bool:`

---

### `face.gd`

`class_name Face` · 49 lines

`godot/scripts/geometry/face.gd`

> Geometry Module — Face enum and helpers Single source for face semantics (per DIRECTION_GLOSSARY §3, §6)

---

### `floor_openings.gd`

`class_name FloorOpenings` · extends `RefCounted` · 108 lines

`godot/scripts/geometry/floor_openings.gd`

> FloorOpenings — a real opening in the floor (R3D-SURFACES SM-6b, 2026-10-06, DS-18): which voxel cells of a GU the floor does NOT have. A grating is not a dark texture, it is an object with holes: `SlabGenerator` skips the cells this returns, on BOTH floor levels (the top plane and the deep one beneath it), so a shaft runs through the ground and the camera sees the void at its bottom. It is the very state the buffer ring's missing deep plane and a crater already are (cells that do not exist), so the mesher, the light planes, the occupancy and the destruction already cope with it. An opening is a rectangle of WHOLE GUs (`gu`, `size`, in raw GU) of one of two patterns: - `slats`: bars of one voxel (1/8 GU, ~12 cm) running along `axis` ("x" or "z"), a bar every `pitch` voxels (2: one bar, one gap), inside a one-voxel FRAME that is always floor. The bars are floor voxels of the opening's `material`, so they are walkable, shootable-through gaps, and a grenade takes them like any floor. - `open`: nothing at all, frame included: a bare shaft (a pit; a hazard for the gameplay milestone, not built). Pure and deterministic, so the selftest pins it without a board.

**Constants / tuning**
- `PATTERNS` = `["slats", "open"]`
- `AXES` = `["x", "z"]`
- `DEFAULT_PITCH` = `2`
- `DEFAULT_MATERIAL` = `"steel_dark"`
- `MIN_DIG` = `2`
- `MAX_DIG` = `8`
- `DEFAULT_BED_MATERIAL` = `"concrete"`

---

### `floor_pile3d.gd`

`class_name FloorPile3D` · extends `RefCounted` · 289 lines

`godot/scripts/geometry/floor_pile3d.gd`

> FloorPile3D — decals lying flat on the 3D board's floor (glass-shard piles, the ground/leaf patch, Tier 4 debris). RENDER3D R3D-6 (item 6). The 2D board draws a landed pane's piles as one `Sprite2D` per cell (`VoxelBoard.spawn_floor_shard_pile`); under the 3D board that renderer is hidden, so the piles — the white band that stays on the floor after a pane is shot out — were not drawn at all. HOW (R3D-9): a pile is DATA — a world-space centre, a level, a variant and an opacity (`VoxelBoard.spawn_floor_shard_pile` hands them over, from `Room._base_shards`); nothing is read from a sprite. One `ArrayMesh` per decal variant (three), rebuilt once per frame at most when a pile changes, so a whole pane's ~650 piles are three draw calls. Depth-tested: a wall in front hides a pile. GEOMETRY (rewritten 2026-09-28, Director: the piles read as screen-facing squares, not the ground's own isometric losango — glass included, not just the newer debris). The quad used to be built by taking a SCREEN-space square and back-projecting it onto the ground through the camera (`ground_affine()`), which is why it always looked axis-aligned to the screen regardless of the camera's angle — a leftover from when this was a `Sprite2D` and the goal was literally "keep the same screen footprint it had as a sprite". It is now a plain flat quad in WORLD space (X/Z, like every other piece of ground geometry — the same convention `Board3DLive._emit_quad()`'s top face and `PropMesh3D` already use), so it shears under the camera exactly like the floor tile beneath it. `half_gu` is a half-side in WORLD units, not screen pixels — 1.0 world unit = 1 GU (8 voxels). State stays where it always was (`Room._base_shards`, base-space); this only draws it.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/floor_decal3d.gdshader"`
- `DEFAULT_HALF_GU` = `0.5 / GeometryCoords.VOXELS_PER_UNIT_AXIS`
- `TILE_GRID` = `8`

**Public API**
- `func attach(board: Node3D, textures: Array, priority: int, lift: float, half_gu: float = -1.0, cull_tiles: bool = false) -> void:`
- `func detach() -> void:`
- `func set_pile(key: Vector3i, variant: int, alpha: float, tint: Color = Color.WHITE) -> void:`
- `func place(id, center: Vector2, level: int, variant: int, alpha: float, tint: Color = Color.WHITE, rot: float = 0.0, scale: float = 1.0) -> void:`
- `func remove(id) -> void:`
- `func clear() -> void:`
- `func pile_count() -> int:`

---

### `footprint_marks3d.gd`

`class_name FootprintMarks3D` · extends `RefCounted` · 84 lines

`godot/scripts/geometry/footprint_marks3d.gd`

> FootprintMarks3D — the prints an agent leaves after walking out of a liquid (M6 F4, `MATERIALS_MASTER_PLAN` §6). Each liquid names a colour and a lifetime in TURNS (`gameplay.footprint`); a mark is placed on every dry cell the agent steps onto for a few steps after leaving it and fades over its lifetime, one turn at a time (`age_turn`), until it is gone. Cosmetic and NOT saved, like every floor mark; a guard will read them later (a clue). The art is PROCEDURAL (a boot sole, two variants mirrored), so it needs no file: ASSETS is not in the repository. Later footprints (puddles, mud, dog droppings: the props milestone) join through `mark()`.

**Constants / tuning**
- `FloorPileRef` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`
- `SIZE_GU` = `0.5`
- `PRIORITY` = `4`
- `LIFT` = `0.024`

**Public API**
- `func attach(board: Node3D) -> void:`
- `func detach() -> void:`
- `func count() -> int:`
- `func mark(centre: Vector2, heading: float, tint: Color, turns: int, level: int, left_foot: bool, strength: float = 1.0) -> void:`
- `func age_turn() -> void:`
- `func clear() -> void:`

---

### `geometry_coords.gd`

`class_name GeometryCoords` · 106 lines

`godot/scripts/geometry/geometry_coords.gd`

> Geometry Module — Coordinate constants and conversions Ported from legacy coordinate system; validated by SLICE-00 Transform Canon

**Constants / tuning**
- `VOXELS_PER_UNIT_AXIS` = `8`
- `VOXEL_TILE_SIZE` = `Vector2i(32, 16)`
- `VOXEL_STEP_PX` = `128.0 / 0.70710678 * 0.8660254 / 8.0`
- `VOXEL_STOREY_HEIGHT_PX` = `VOXEL_STEP_PX * 8.0`
- `LEVELS_PER_STOREY` = `8`
- `PLAYABLE_STOREY` = `10`
- `PLAYABLE_LEVEL` = `PLAYABLE_STOREY * LEVELS_PER_STOREY`
- `TEX_AUTHORING_N` = `16`
- `VOXEL_ATOM_H` = `36`
- `VOXEL_TILE_H` = `16`
- `FLOOR_TOP_LEVEL` = `PLAYABLE_LEVEL - 1`
- `FLOOR_DEEP_LEVEL` = `PLAYABLE_LEVEL - 2`

---

### `glass_crack_mirror3d.gd`

`class_name GlassCrackMirror3D` · extends `Node3D` · 364 lines

`godot/scripts/geometry/glass_crack_mirror3d.gd`

> GlassCrackMirror3D — the 3D board's twin of every live `GlassCrackSprite`. RENDER3D R3D-6 item 2 (moved here from R3D-4e-4b). `VoxelBoard.spawn_glass_crack()` / `spawn_glass_craze()` produce each crack as a RECORD: the centre voxel, the face, the run axis, the span, the pane bounds and `params`, every shader parameter as data (the occupancy cut and the opening void included). This node gives each record a quad on the pane's plane in the 3D world and copies `params` into it every frame. **R3D-9: it reads the record and nothing else** — not the 2D sprite, not its ShaderMaterial; the sprite is the same record's 2D consumer, until R3D-END. Nothing here decides a crack. PLACEMENT. The record says which voxel the crack is centred on (`impact_cell`, `impact_level`, `face`), which way the pane runs (`run_axis`: 0 = along X, 1 = along Z) and how large the sheet is (`crack_span`, in voxels). The quad is that many voxels wide and tall, centred on the impact voxel, standing on the face's own plane, and carries the sprite's UV so the shader's `off` is the same run/level offset it is in 2D.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/glass_crack3d.gdshader"`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `MIRRORED` = `[ "crack_sheet", "crack_span", "crack_pane_lo", "crack_pane_hi", "crack_field", "crack_tile_span", "crack_field_origin", "crack_field_dir", "crack_occupancy", "crack_occ_size", "crack_occ_origin", "crack_hole_cut", "crack_opening", "crack_opening_origin", "crack_opening_size", "crack_opacity", ]`
- `STRIP_TONE_TOP` = `0.85`
- `STRIP_TONE_END` = `0.5`
- `STRIP_TONE_BOTTOM` = `0.4`
- `FACE_LIFT_VOXELS` = `0.05`
- `OPEN_MAX` = `16`
- `OPEN_TEXELS_PER_VOXEL` = `12`

**Public vars**
- `var pane_materials: Array = []`

**Public API**
- `func setup(renderer: VoxelBoard, ground_level: int) -> void:`
- `func twin_count() -> int:`

---

### `glass_pane_grouper.gd`

`class_name GlassPaneGrouper` · 270 lines

`godot/scripts/geometry/glass_pane_grouper.gd`

> Geometry Module — GlassPaneGrouper (GLASS_MASTER_PLAN §4, G2). Stamps `Slice.pane_id` on every glass slice in an EdgeRegistry so the cascade (G3) can take a whole continuous surface from one hit. Run once at map load, right after SliceGenerator.generate(), never per shot. Two producers, one consumer: · BLOCKS — "um bloco é um bloco" (G-D2). Every glass `solid_block_instance` footprint cell is merged into one set and FLOOD-FILLED into connected components (§4.2); each component is one pane. This is deliberately NOT per-authored-instance: PLAYGROUND spells a 3-wide glass block as three adjacent 1×1 declarations, and those are one block, not three. · PANELS — contiguous coplanar half-thickness faces. Union-find: two glass panel slices are the same pane when they share a face orientation AND their owning GUs are adjacent along that face's RUN axis (perpendicular to Face.delta). A lone panel is its own pane. Every glass slice leaves this pass with a non-empty `pane_id`.

**Constants / tuning**
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `MAX_PANE_RUN_GU` = `8`
- `MAX_PANE_STOREYS` = `4`

---

### `glass_voxel_fall3d.gd`

`class_name GlassVoxelFall3D` · extends `Node3D` · 433 lines

`godot/scripts/geometry/glass_voxel_fall3d.gd`

> GlassVoxelFall3D — G-D55 as the Director refined it (2026-10-10): the glass that lost its support falls VOXEL BY VOXEL, each a small block of the pane carrying its own piece of the crack, and only becomes shards where it hits what is under it. *"Tudo acontecendo ao mesmo tempo, com variações internas de velocidade e ângulo […] voxels mais longes e mais baixos caem primeiro, voxels mais perto e mais altos caem depois. Mas é apenas uma leve influência […] Deixa os voxels +aprox 1/4 de segundo parados antes de cair […] randomizado entre 1/3 e 1/5."* (2026-10-11: the rest moved off the voxels — the pane now stands on the board while its support is walked — and the swap became a crossfade, `FADE_IN`.) THE MOTION IS CLOSED FORM, per voxel (B4: every number hashed off its base cell, never `randf`): it waits `FALL_FROM_FRAME` frames (the far and low ones; the near and high up to `ORDER_LEAD_FRAMES` more: a slight lead), then falls under its own g (a spread of g), with its own small push (up, out along the pane's normal, sideways) and its own tumble (a hashed axis and speed); it stops at the first frame its lowest corner reaches the top of what stands under its column (the pane's base, a floor) — so the impact frame and the impact point are known at the start, and the shard rain for the whole event is ONE overlay whose flights start at those frames and points. DRAWING: a handful of MultiMeshes, never a node per voxel (the Mali pays per draw): per (material, pane orientation) the broad faces on the pane's material and the thickness on its edge twin (every edge marked broken: the rim ink), and per live crack one quad per voxel it covers, on the crack's own material in its per-voxel mode (`crack_per_voxel`: INSTANCE_CUSTOM.xy is the voxel's offset in the crack, so the ink is the pane's own). The body materials are copies with the opening cut off (a falling voxel is not in the pane any more) and the rim ink read in model space (it does not slide over a moving voxel). Aged in drawn frames, 60 per second, never seconds: a stalled frame must not swallow the fall.

**Constants / tuning**
- `FADE_IN` = `[0.0, 0.04, 0.15, 0.31, 0.5, 0.69, 0.85, 0.96, 1.0]`
- `FALL_FROM_FRAME` = `2`
- `MAX_FALL_FRAMES` = `240`
- `HORIZONTAL_FACE` = `4`

**Public API**
- `func setup(live: Node, entries: Array, cracks: Array, on_impact: Callable) -> Array:`
- `func set_landings(landing_of: Dictionary) -> Array:`
- `func elapsed() -> int:`
- `func show_cracks() -> void:`
- `func start() -> void:`

---

### `grenade_draw.gd`

extends `"res://godot/scripts/geometry/aim_sequence.gd"` · 207 lines

`godot/scripts/geometry/grenade_draw.gd`

> GrenadeDraw: the whole throw as he plays it (Director, 2026-12-26: *"o saque da granada pode ser o mesmo da pistola com casaco e o mesmo da pistola com mochila"*; *"Se ele estiver com alguma arma ela fica empunhada pela outra mão"*). No timeline of its own, three put end to end: the PISTOL's draw of his posture and dress, up to where it comes out of the coat or from under the pack, with the grenade in the hand the throw from its cocked pose on: his standing one, `BowlThrow`, or `KneelDraw.throw_of` with a weapon out, his left hand on it all along and the pose he aimed it in at the end. A long gun is there already, by its fore-end; a pistol changes hands first and last No `class_name`, as `AimSequence`: preload it.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `LEGS` = `["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "LeftToe_End", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "RightToe_End"]`
- `IDLE_T` = `90.0 / 24.0`
- `TO_COCKED` = `7`
- `CHANGE` = `5`
- `LEAVES` = `1`
- `FLIP` = `Basis(Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, -1.0))`
- `MIRROR` = `Basis(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.0))`
- `HELD_WAY` = `Vector3(0.35, -0.7, 0.62)`
- `HELD_REACH` = `0.72`
- `HELD_ELBOW` = `Vector3(0.8, -0.6, -0.4)`
- `HELD_BARREL` = `Vector3(0.3, -0.6, 0.74)`
- `LEANT_BARREL` = `Vector3(0.2, -0.35, 0.92)`

**Public API**
- `func at(weight: float) -> Dictionary:`
- `func gun_bone() -> String:`

---

### `ground_canvas3d.gd`

`class_name GroundCanvas3D` · extends `RefCounted` · 278 lines

`godot/scripts/geometry/ground_canvas3d.gd`

> GroundCanvas3D — a 2D overlay's flat drawing, re-issued on the 3D board's ground plane. RENDER3D R3D-5b. The ground-plane gameplay overlays (movement range, path preview, the selection diamond, ...) draw in 2D canvas pixels on top of everything, so under a 3D board they paint over the actors and the props (the Director saw the movement outline cut the agent's hat and a grenade). This keeps each overlay's own drawing code and changes only WHERE it lands. HOW: it has the four `CanvasItem` calls those overlays use — `draw_colored_polygon`, `draw_line`, `draw_polyline`, `draw_circle` — so an overlay draws into it exactly as it draws into itself (`var c = _ground if _ground != null else self`). Each call is tessellated in 2D (a line becomes a quad `width` px thick, measured on SCREEN, as the 2D line was), every vertex is carried onto the ground plane by the board's own 2D→ground affine, and one `ArrayMesh` per redraw is published. WHY THE LOOK DOES NOT CHANGE: the ground plane maps to the screen affinely, so a vertex placed on the ground from a 2D point projects back to that very pixel. What changes is depth: a tile behind a wall is hidden by it, and the agent's billboard, which stands in front of the floor, covers the tile under his feet. `ground_canvas3d_selftest` proves the pixel identity through the real camera. LAYERING. 2D `z_index` decided which overlay sat over which; here `priority` (material render priority) does, and each canvas sits at its own `lift` above the floor so coplanar overlays never z-fight the floor or each other.

**Constants / tuning**
- `SHADER_MIX` = `"res://godot/shaders/ground_overlay3d.gdshader"`
- `SHADER_MUL` = `"res://godot/shaders/ground_overlay3d_mul.gdshader"`
- `SHADER_BEHIND_GLASS` = `"res://godot/shaders/ground_overlay3d_behind_glass.gdshader"`
- `GLASS_FADE` = `0.3`
- `CIRCLE_SEGMENTS` = `48`

**Public API**
- `func attach(board: Node3D, priority: int, lift: float, multiply: bool = false) -> void:`
- `func follow_visibility_of(owner: CanvasItem) -> void:`
- `func begin(owner: CanvasItem) -> void:`
- `func end() -> void:`
- `func clear() -> void:`
- `func begin_empty() -> void:`
- `func vertices() -> PackedVector3Array:`
- `func colors() -> PackedColorArray:`
- `func detach() -> void:`
- `func draw_colored_polygon(points: PackedVector2Array, color: Color) -> void:`
- `func draw_polygon(points: PackedVector2Array, colors: PackedColorArray) -> void:`
- `func draw_set_transform(position: Vector2 = Vector2.ZERO, rotation: float = 0.0, scale: Vector2 = Vector2.ONE) -> void:`
- `func draw_rect(rect: Rect2, color: Color, filled: bool = true, width: float = -1.0, _antialiased: bool = false) -> void:`
- `func draw_string(_font: Font, pos: Vector2, text: String, _alignment: int = 0, _width: float = -1.0, font_size: int = 16, color: Color = Color.WHITE) -> void:`
- `func draw_line(from: Vector2, to: Vector2, color: Color, width: float = 1.0, _antialiased: bool = false) -> void:`
- `func draw_polyline(points: PackedVector2Array, color: Color, width: float = 1.0, antialiased: bool = false) -> void:`
- `func draw_circle(center: Vector2, radius: float, color: Color) -> void:`

---

### `ground_decals3d.gd`

`class_name GroundDecals3D` · extends `RefCounted` · 170 lines

`godot/scripts/geometry/ground_decals3d.gd`

> GroundDecals3D — the map's `ground_decals` section drawn on the floor (R3D-SURFACES S2). A ground decal is a GU-sized photographic mark (leaves, mud, a puddle) lying on the floor. It is ANCHORED on the voxel lattice: `at` = (x, y) in GU, any multiple of 1/8 GU (the board's own voxel; it was a half-GU lattice until 2026-10-06), so an integer pair is the shared CORNER of four GUs, `+ 0.5` the middle of an edge, and any other voxel position a place inside a GU. `rot` is free. The size is always one GU. It rides `FloorPile3D`, the path the glass-shard pile and the Tier 4 debris already use, one node set per `kind`. COSMETIC: the map declares it, nothing saves it. The one thing it must not do is outlive its floor, so a decal is dropped when any floor-top voxel of its footprint is gone (a crater under a leaf would show the leaf floating one voxel above it).

**Constants / tuning**
- `ART_DIR` = `"res://ASSETS/materials/_generic/decals/"`
- `MAX_VARIANTS` = `3`
- `LIFT` = `0.021`
- `PRIORITY` = `3`
- `FloorPileRef` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`
- `SurfaceRulesRef` = `preload("res://godot/scripts/systems/surface_rules.gd")`

**Public API**
- `func attach(board: Node3D, instances: Array, level: int, floor_tags_of: Callable = Callable()) -> void:`
- `func detach() -> void:`
- `func count() -> int:`
- `func refresh(has_floor: Callable) -> void:`

---

### `ground_grid.gd`

`class_name GroundGrid` · extends `RefCounted` · 52 lines

`godot/scripts/geometry/ground_grid.gd`

> GroundGrid — the game's isometric cell lattice as closed-form maths, with no TileMapLayer in it. RENDER3D R3D-5a. Until now every "which cell is here" and "where is this cell" went through `floor_layer.map_to_local()` / `local_to_map()`: a floor TileMapLayer was being asked a question that has one answer, fixed by the TileSet's 256×128 diamond. That kept a 2D tilemap in the middle of INPUT and of every actor's placement, which is what R3D-5 exists to remove. This is the same lattice, measured rather than assumed (2026-09-18, `tileset_blocks.tres` (deleted at R3D-RETIRE-2D), tile_shape ISOMETRIC, layout DIAMOND_DOWN): map_to_local(c) = ((c.x − c.y) · 128 + 128, (c.x + c.y) · 64 + 64) and `ground_grid_selftest` asserts it against a REAL TileMapLayer on the game's own TileSet, for a range of cells and for random points, so this can never quietly disagree with the tilemap it replaces. Coordinates here are FLOOR-LAYER-LOCAL, exactly as `map_to_local()` returns them; the caller applies the layer's transform and the room's `VISUAL_GRID_OFFSET`, as it always did.

**Constants / tuning**
- `HALF_W` = `128.0`
- `HALF_H` = `64.0`

---

### `ground_scatter.gd`

`class_name GroundScatter` · extends `RefCounted` · 131 lines

`godot/scripts/geometry/ground_scatter.gd`

> GroundScatter — expands the map's `ground_scatter` zones into placed stamps (R3D-SURFACES SM-2, 2026-10-06; SURFACES_MASTER_PLAN §4-§5). A scatter ITEM is `{zone, kind, density?, seed, scale?}`: the kind is a CLUSTER STAMP (several decals baked into one image), the zone a rectangle in raw GU. The expansion is a pure function of the item, so it is the same in every run and on every machine (B4: positions come from FNV-1a of `kind|seed|cell`, never from a RNG): a jittered grid of cell side `1 / sqrt(density)` GU, one stamp per cell at a jittered position (snapped to the voxel lattice, 1/8 GU), with a free rotation and a scale in the kind's range. A stamp is dropped when the floor rules forbid its kind under it (`SurfaceRules`: no leaf in the desert) or when something stands where it would lie (a wall, a block, a prop: `blocked`), both QUIETLY here and counted, because a zone of three thousand cells must not print three thousand errors. Stacking is allowed: two stamps may overlap, and so may two kinds in one zone.

**Constants / tuning**
- `SurfaceRulesRef` = `preload("res://godot/scripts/systems/surface_rules.gd")`

---

### `ground_transitions3d.gd`

`class_name GroundTransitions3D` · extends `RefCounted` · 205 lines

`godot/scripts/geometry/ground_transitions3d.gd`

> GroundTransitions3D — the feathered border between two organic ground materials (R3D-SURFACES transitions, 2026-10-06). The floor of a map is a grid of GUs, and each GU wears one material, so where grass meets dirt the eye sees a ruler-straight line. For every floor GU that touches (edge or corner) a GU of a DIFFERENT organic ground, this puts one flat quad over it that wears the neighbour's photographic plane with an alpha feathered by `ground_transition3d.gdshader`: 0.5 on the shared edge, 0 one band-width away, the iso-line moved in and out by a world-space noise. The neighbour does the same with this GU's photo, so both sides show the same mix at the edge and no priority between materials is needed. WHICH pairs: both materials declare a `photo` floor (`MaterialDef.surface_floor`), i.e. organic ground. A human material (concrete, tile) keeps today's hard GU edge; a regular, right-angled transition for those is the same mechanism with no noise and is not built yet. An undeclared GU (the "earth" sentinel) is not a target. COSMETIC, like `GroundDecals3D`: the map declares it, nothing saves it, and a quad whose GU lost any floor-top voxel ends (`refresh()`, from `Room.bump_world_revision()`), so a crater never wears a feather floating over it.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/ground_transition3d.gdshader"`
- `LIFT` = `0.012`
- `PRIORITY` = `1`
- `NOISE_SIZE` = `256`
- `NOISE_SEED` = `7`
- `NEIGHBOURS` = `[ [Vector2i(-1, 0), 1], [Vector2i(1, 0), 2], [Vector2i(0, -1), 4], [Vector2i(0, 1), 8], [Vector2i(-1, -1), 16], [Vector2i(1, -1), 32], [Vector2i(-1, 1), 64], [Vector2i(1, 1), 128], ]`

**Public API**
- `func attach(board: Node3D, gu_material: Dictionary, is_organic: Callable, level: int) -> void:`
- `func detach() -> void:`
- `func count() -> int:`
- `func refresh(has_floor: Callable) -> void:`

---

### `hand_grip.gd`

extends `RefCounted` · 232 lines

`godot/scripts/geometry/hand_grip.gd`

> HandGrip: the fingers of one hand closed on a small thing until they touch it, and the one that presses put on its button (MOVEMENT §11.3's H6 and H7, 2027-01-01). Worked out on the hand's own bones, as the two hands' and the two figures' are not rolled alike: an axis is told from the hand (along the fingers, toward the thumb, out of the palm), never from a bone. A finger's joints bend one way only, inward, each as far as a joint does. Pure: a skeleton in, the turns of its finger bones out. No `class_name`: preload it.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FINGERS` = `["Index", "Middle", "Ring", "Pinky"]`
- `THICK` = `0.0065`
- `SKIN` = `0.010`
- `WRAP` = `[75.0, 90.0, 60.0]`
- `STEP` = `3.0`
- `BACK` = `24.0`
- `THUMB_LEAST` = `[-25.0, -40.0, 0.0, 0.0]`
- `THUMB_MOST` = `[50.0, 40.0, 45.0, 60.0]`
- `INDEX_LEAST` = `[-15.0, -25.0, 5.0, 5.0]`
- `INDEX_MOST` = `[75.0, 25.0, 95.0, 55.0]`

**Public vars**
- `var along: Vector3`
- `var across: Vector3`
- `var palm: Vector3`
- `var held: Transform3D`
- `var half: Vector3`
- `var tube: bool = false`
- `var grip: Dictionary = {}`
- `var open: Dictionary = {}`
- `var pressed: Dictionary = {}`
- `var misses: float = 0.0`
- `var inside: float = 0.0`

**Public API**
- `func setup(skeleton: Skeleton3D, side: String, stand: Dictionary) -> bool:`
- `func put(axes: Basis, size: Vector3, round_: bool, at: Vector2) -> void:`
- `func wrap(but: String, most: float = 1.0) -> void:`
- `func press(finger: String, spot: Vector3, out: Vector3, travel: float) -> void:`
- `func under_thumb(out: Vector3) -> Vector3:`
- `func beside_thumb() -> Array:`
- `func measure() -> void:`
- `func bones() -> Array:`

---

### `idle_acts.gd`

`class_name IdleActs` · extends `RefCounted` · 36 lines

`godot/scripts/geometry/idle_acts.gd`

> IdleActs — which idle a guard stands in next (ENEMIES, 2026-12-21, Director: *"um mecanismo que selecione as diferentes poses e crie uma sequencia logica, ainda que randomica, tentando usar o mesmo loop depois que os demais ja tiverem sido utilizados"*). A shuffled DECK of acts: every act is dealt once before any is dealt again, and the first card of a new deck is never the last one dealt. The caller owns the random numbers (a guard's own, seeded from its name), so the same guard plays the same sequence in every run. The deck knows nothing of clips, hands or turns: the caller lists the acts it may use and what each one is.

**Public API**
- `func next(rng: RandomNumberGenerator) -> String:`

---

### `impact_burst3d.gd`

`class_name ImpactBurst3D` · extends `MeshInstance3D` · 89 lines

`godot/scripts/geometry/impact_burst3d.gd`

> ImpactBurst3D — the comic-book burst of a blow (Director, 2026-12-13: behind the head, no hole, the white continuous): a flat star facing the camera, a step behind the head so the head covers its middle. It lasts three frames; `show_at` says when it is over.

**Constants / tuning**
- `STEP_S` = `1.0 / 24.0`
- `STEPS` = `[0.82, 0.95, 1.08]`
- `RADIUS_GU` = `0.19`
- `BEHIND_GU` = `0.13`
- `SPIKES` = `14`
- `SPIKE_LENGTHS` = `[1.0, 0.80, 0.92, 0.76]`
- `COMMON` = `"common"`
- `SPECIAL` = `"special"`
- `DEADLY` = `"deadly"`
- `SPECIAL_DEADLY` = `"special_deadly"`
- `COLORS` = `{COMMON: Color(1.0, 0.82, 0.12), SPECIAL: Color(0.62, 0.22, 0.95), DEADLY: Color(0.80, 0.004, 0.008), SPECIAL_DEADLY: Color(0.62, 0.22, 0.95)}`
- `DEADLY_SIZE` = `1.4`
- `DEADLY_HEART` = `0.72`
- `SECOND_SIZE` = `1.7`

**Public API**
- `func set_kind(kind: String) -> void:`
- `func show_at(head: Vector3, t: float) -> bool:`

---

### `junction_resolver.gd`

`class_name JunctionResolver` · 181 lines

`godot/scripts/geometry/junction_resolver.gd`

> Geometry Module — Junction Resolver: fills V-junction corner columns. Rewritten (JUNCTION-02): the previous version reconstructed GU cells from voxel-index vertex coordinates and divided them back down by 8. That broke whenever a vertex used the "+7" near-edge offset (true for one axis of almost every vertex _get_edge_vertices produced) instead of a clean multiple of 8 — integer division silently floored into the wrong bucket, so the resolver picked a cell adjacent to the elbow instead of the true diagonal notch. This version never touches voxel coordinates for the detection step: it stays in GU-cell space the whole time, using the faces already recorded on each Edge. Scope: V-junctions (2 walls) and free-standing wall ends (3 walls, all genuinely open — e.g. a divider stopping next to a gate) both get filler columns, one per adjacent (non-opposite) pair of occupied faces at the cell. A true T-junction (a wall butting flush into another, already-solid wall) also presents as 3 faces on a naive count, but EdgeExtractor's exposure culling (see edge_extractor.gd) already removes the spurious flush-contact face before this ever sees it, so it correctly reduces to 2 opposite (straight-through) faces — 0 columns, nothing to fill. This only works because that culling fix landed first; see JUNCTION-01b prompt. X-junctions (4 walls) are intentionally skipped — assumed already covered by surrounding wall geometry; revisit only if a real gap is reported there.

---

### `kneel_draw.gd`

extends `"res://godot/scripts/geometry/aim_sequence.gd"` · 418 lines

`godot/scripts/geometry/kneel_draw.gd`

> KneelDraw: a long gun's draw when he is on one knee (MOVEMENT §11.6 step 4; `DESIGN` §8.2: *"the crouched shot keeps the kneeling legs under the standing draw / aim's upper body"*). (`throw_of`: the grenade thrown from the same knee.) No long gun has a timeline for it: this is the weapon's own standing draw (`AimSequence`, or `PackDraw` in black), its length, its stops and its gun, with the Hips and the legs of the kneel (the last frame of `crouch`) under every stop. Everything above the Hips keeps the place it has standing against his chest and against the world, so the barrel comes out as level as the standing one and the hands are where the weapon's own timeline put them. No `class_name`, as `AimSequence`: preload it.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `KNEEL` = `"crouch"`
- `IDLE_T` = `90.0 / 24.0`
- `LEGS` = `["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "LeftToe_End", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "RightToe_End"]`
- `LEG_CAPSULES` = `[["LeftUpLeg", "LeftLeg", 0.055], ["LeftLeg", "LeftFoot", 0.05], ["RightUpLeg", "RightLeg", 0.055]]`
- `ON_THE_GUN` = `0.07`
- `TRUNK` = `["Spine", "Spine1", "Spine2"]`
- `LEAN` = `12.0`
- `LEAN_STEP` = `3.0`
- `KEPT` = `0.85`
- `THROW_UP` = `25.0`
- `THROW_TRUNK` = `[[9.0, Vector3(-14.0, -62.0, 0.0)], [12.0, Vector3(-12.0, -42.0, -6.0)], [15.0, Vector3(4.0, 5.0, -10.0)], [18.0, Vector3(18.0, 24.0, -4.0)]]`
- `THROW_ARM` = `[[9.0, Vector3(50.0, -0.25, 0.97)], [12.0, Vector3(122.0, -0.25, 0.93)], [15.0, Vector3(188.0, -0.05, 0.98)], [18.0, Vector3(285.0, 0.12, 0.92)]]`
- `THROW_PALM` = `[[9.0, Vector3(-1.0, 0.2, 0.0)], [12.0, Vector3(-0.8, 0.4, 0.6)], [15.0, Vector3(0.0, 0.0, 1.0)], [18.0, Vector3(0.0, -1.0, 0.2)]]`
- `THROW_ELBOW` = `[[9.0, Vector3(-0.3, -1.0, 0.0)], [12.0, Vector3(-0.8, -0.5, -0.2)], [15.0, Vector3(-1.0, 0.0, 0.4)], [18.0, Vector3(-1.0, -0.4, 0.0)]]`
- `FREE_ARM` = `[[9.0, Vector3(0.05, 0.38, 0.92)], [12.0, Vector3(0.3, 0.15, 0.9)], [15.0, Vector3(0.55, -0.5, 0.5)], [18.0, Vector3(0.45, -0.75, 0.4)]]`
- `FREE_REACH` = `[[9.0, 0.97], [12.0, 0.9], [15.0, 0.65], [18.0, 0.62]]`
- `SHOULDER_RISE` = `22.0`
- `PALM` = `0.06`
- `ON_THE_LEG` = `0.01`

**Public API**
- `func at(weight: float) -> Dictionary:`
- `func gun_bone() -> String:`
- `func shown_from() -> float:`
- `func way_round(weight: float) -> Animation:`

---

### `liquid_falls3d.gd`

`class_name LiquidFalls3D` · extends `MeshInstance3D` · 227 lines

`godot/scripts/geometry/liquid_falls3d.gd`

> LiquidFalls3D — the WATERFALLS of one body of liquid (consolidation, 2026-10-18; Director: "a queda de uma cachoeira, derrubando liquido dentro do container"). Purely visual: the flow over a step is the plane's own (`FluidPlane` virtual pipes); this draws, at every edge `FluidPlane.falls()` finds, a curtain from the lip down to the surface below, arcing out a little as a jet leaves a mouth, and a ring of foam where it lands. One mesh a body, rebuilt from the live falls each frame while anything falls (a handful of edges: a few dozen vertices); empty and asleep otherwise.

**Constants / tuning**
- `SHADER` = `preload("res://godot/shaders/liquid_fall3d.gdshader")`
- `UNIT` = `1.0 / 8.0`
- `SEGMENTS` = `6`
- `THROW_GU` = `0.06`
- `SPLASH_GU` = `0.42`
- `FLOW_FULL` = `0.12`
- `SURFACE_LIFT` = `0.01`
- `SHEET_PRIORITY` = `0`
- `LIP_BACK_GU` = `0.1`
- `LIP_UV` = `0.15`
- `SINK_GU` = `0.03`
- `STEAM` = `Color(0.93, 0.95, 0.98, 0.2)`
- `STEAM_PER_SECOND` = `2.5`
- `STEAM_SCALE` = `0.6`
- `STEAM_STYLE` = `{"growth": 1.4, "damp": 3.5, "fade_in": 0.2}`

**Public vars**
- `var plane: RefCounted = null`
- `var smoke: Node = null`
- `var count: int = 0`

**Public API**
- `func setup(fluid_plane: RefCounted, base_y: float, params: Dictionary) -> void:`
- `func rebuild() -> void:`

---

### `liquid_flame_tongues.gd`

`class_name LiquidFlameTongues` · extends `MultiMeshInstance3D` · 108 lines

`godot/scripts/geometry/liquid_flame_tongues.gd`

> LiquidFlameTongues — tongues of flame (labaredas) over a burning liquid (M6 F5, experiment of 2026-10-18). One `MultiMeshInstance3D` for a whole body: `PER_CELL` Y-billboarded teardrop quads for every plane cell, drawn by `liquid_flame3d.gdshader` (the shape and colour are the shader's, from scrolling noise). A cell's quads grow with its `LiquidFire.visual` level and collapse to nothing at 0, so a front sweeps and a put-out cell dies away exactly as the sheet's glow does. The instance data is rewritten as one buffer, only while something burns. PURELY VISUAL; real time.

**Constants / tuning**
- `SHADER` = `preload("res://godot/shaders/liquid_flame3d.gdshader")`
- `PER_CELL` = `4`
- `FLOATS` = `16`
- `LIFT` = `0.03`
- `UNIT` = `1.0 / 8.0`

**Public vars**
- `var fire: RefCounted = null`

**Public API**
- `func setup(burn: RefCounted, base_y: float, flame_width: float, flame_height: float) -> void:`
- `func update_frame() -> void:`

---

### `liquid_flames.gd`

`class_name LiquidFlames` · extends `RefCounted` · 77 lines

`godot/scripts/geometry/liquid_flames.gd`

> LiquidFlames — the flame BALLS of a burning liquid (M6 F5, Director 2026-10-18: *"as mesmas bolinhas de fogo da explosão, em toda a extensão que estiver queimando. Nascem no chão, vão subindo com variadas velocidades e tamanhos, e somem"*). It spawns nothing of its own: the blast's fire is `EmberOverlay` glows (yellow-hot, cooling to red, a soft halo, born and dying), and these are the same embers, born on the surface of the cells whose `LiquidFire.visual` level is above `HOT_LEVEL`, anchored in 3D on the oil, each with its own life, rise speed and size, so a front that sweeps across the pool is followed by flames and a cell that is put out stops throwing them as its level falls. PURELY VISUAL. The rate follows the number of hot cells up to `MAX_PER_SECOND` a body (a flooded floor does not become a thousand particles); the cells are picked at random.

**Constants / tuning**
- `SPARK_SHARE` = `0.3`
- `PER_CELL_PER_SECOND` = `4.5`
- `MAX_PER_SECOND` = `220.0`
- `MAX_DT` = `0.1`
- `LIFE_MIN` = `0.6`
- `LIFE_MAX` = `1.7`
- `RISE_MIN_PX_S` = `90.0`
- `RISE_MAX_PX_S` = `300.0`
- `SIZE_MIN` = `0.25`
- `SIZE_MAX` = `0.9`
- `LIFT_GU` = `0.05`
- `SMOKE_OIL` = `Color(0.13, 0.11, 0.10, 0.78)`
- `SMOKE_STEAM` = `Color(0.9, 0.92, 0.95, 0.42)`
- `SMOKE_SCALE` = `1.2`
- `SMOKE_MAX_PER_FRAME` = `24`

**Public vars**
- `var rate_scale: float = 1.0`

**Public API**
- `func tick(dt: float, fire: RefCounted, base_y: float, embers: Node, smoke: Node = null) -> void:`

---

### `liquid_sheet3d.gd`

`class_name LiquidSheet3D` · extends `MeshInstance3D` · 219 lines

`godot/scripts/geometry/liquid_sheet3d.gd`

> LiquidSheet3D — the sheet of one body of liquid (M6, `MATERIALS_MASTER_PLAN` §6): ONE mesh over the body's interior, drawn by `water_study3d.gdshader` in the look the liquid's controls say. Two shapes. STATIC (no plane): a flat quad, the whole rectangle wet, as the study drew it. DRIVEN (a `FluidPlane`): a grid of vertices, one per cell corner, whose HEIGHT is the plane's depth there (a voxel is 1/8 GU) and whose vertex alpha is the wetness (a dry cell draws nothing, the shore fades in over the first voxel). The plane is the turn's truth; the sheet EASES toward it every frame so a tick moves the level smoothly, and the look itself (waves, bubbles, flow) keeps looping in real time whether or not the game is paused.

**Constants / tuning**
- `SHADER` = `preload("res://godot/shaders/water_study3d.gdshader")`
- `UNIT` = `1.0 / 8.0`
- `EASE_PER_SECOND` = `2.5`
- `LIFT` = `0.03`
- `WET_VOXELS` = `0.5`
- `FRAMES_PER_TICK` = `10`

**Public vars**
- `var fire: RefCounted = null`
- `var surface: RefCounted = null:`
- `var use_thread: bool = true`
- `var plane: RefCounted = null`
- `var auto_tick_seconds: float = 0.0`

**Public API**
- `func setup(rect: Rect2, base_y: float, params: Dictionary, flow: Vector2, fluid_plane: RefCounted) -> void:`
- `func set_fire_surface(amount: float) -> void:`
- `func surface_y() -> float:`
- `func tick() -> void:`
- `func snap() -> void:`

---

### `lock_scene.gd`

extends `RefCounted` · 355 lines

`godot/scripts/geometry/lock_scene.gd`

> LockScene: a figure opens a lock with two tools (MOVEMENT §11.3's I5): he steps up to it, goes down on the game's kneel, takes a wrench and a pick from his pockets, works the pins one by one with his head to them, loses them once and begins again, turns the cylinder, puts the tools away and gets up. The wrench stays in the keyhole in his left hand; the pick goes in and out in his right one. Pure, as `ControlScene`: a skeleton, how he stands and kneels and where the keyhole is in, one animation out. `LockUse` plays it, and draws the cylinder by `angle_at()` and the tools by `tool_at()`. Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies and its hand. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `LEFT` = `0`
- `RIGHT` = `1`
- `METRE` = `1.0 / 1.96`
- `KEYHOLE` = `0.053`
- `DOOR` = `0.045`
- `WALK_S` = `0.6`
- `KNEEL_S` = `Bodies.KNEEL_S`
- `FROM_DOOR` = `0.285`
- `STEP_LEAST` = `0.015`
- `LIFT` = `0.03`
- `TO_POCKET` = `Vector2(0.30, 0.78)`
- `TO_LOCK` = `Vector2(0.98, 1.50)`
- `LATER` = `0.20`
- `WORKS` = `1.80`
- `PINS` = `[ [0.00, 0.75, 3, 1.0, 4.0], [0.90, 0.45, 1, 0.8, 7.0], [1.50, 0.55, 2, 0.55, 10.0], [2.20, 0.40, 1, 0.35, 0.0], [3.15, 0.60, 3, 1.0, 5.0], [3.85, 0.40, 1, 0.75, 9.0], [4.40, 0.70, 1, 0.45, 13.0]]`
- `SLIPS` = `3`
- `TURNS` = `Vector2(5.25, 5.60)`
- `TURNED` = `58.0`
- `DONE` = `5.85`
- `AWAY_S` = `0.50`
- `DROP_S` = `0.14`
- `RISES` = `0.52`
- `DOWN_ALREADY` = `0.27`
- `STROKE` = `0.030`
- `LIFTS` = `0.10`
- `ARM_M` = `0.110`
- `WRENCH_AT` = `28.0`
- `PICK_FROM` = `Vector3(-0.036, -0.020, -0.052)`
- `EASY` = `0.93`
- `LEAN_MOST` = `0.6`
- `POCKET` = `Vector3(0.088, 0.035, 0.02)`
- `CURL_TOOL` = `0.50`
- `CURL_OPEN` = `0.10`
- `EAR` = `0.16`

**Public vars**
- `var error: String = ""`
- `var short: float = 0.0`

**Public API**
- `func write(skeleton: Skeleton3D, stand: Animation, key: Vector3, path: NodePath, upright: Animation = null) -> Animation:`
- `func length() -> float:`
- `func angle_at(t: float) -> float:`
- `func has_tool(x: int, t: float) -> bool:`
- `func tool_at(x: int, t: float) -> Transform3D:`

---

### `mesh_prop_instance.gd`

`class_name MeshPropInstance` · 35 lines

`godot/scripts/geometry/mesh_prop_instance.gd`

> Geometry Module — MeshPropInstance: one Tier 3/4 prop's placement record. R3D-PROPS Tier 3/4 (small/medium non-destructible props with cosmetic soot/smoke by proximity, and medium/large organic props that swap for a fragment-cube VFX burst on impact) never become `VoxelStore` state — rule 8 does not apply to them, there is no voxel here to place. This is the data `Board3DLive` reads to build one `PropMesh3D` per instance and `Room` reads to resolve a blast's proximity effect against.

**Public vars**
- `var id: String`
- `var cell: Vector2i`
- `var level: int`
- `var material_id: String`
- `var mesh_tier: int`
- `var mesh_size: Vector3`
- `var surface_materials: Dictionary = {}`
- `var model_path: String = ""`
- `var model_rotation_deg: Vector3 = Vector3.ZERO`
- `var fragment_division: int = 0`
- `var shattered: bool = false`

---

### `object_mesh3d.gd`

`class_name ObjectMesh3D` · extends `Node3D` · 210 lines

`godot/scripts/geometry/object_mesh3d.gd`

> ObjectMesh3D — a free-moving object (a thrown grenade, a spinning pickup, a probe) as a real mesh on the 3D board. RETIRE-2 of R3D-RETIRE-2D. `ACTOR` D65: static props are meshes. This replaces the `Sprite2D` props that reached the board through `PropBillboard3D` from baked frames: the model brings the geometry, OUR material registry the colour (D66, through `PropMesh3D.build_model`), and the board's cell planes the light, so a prop is lit and sooted like the walls around it. THE 2D CONTRACT IS KEPT, THE 2D NODE IS NOT. The thrown grenade's flight is authored in 2D screen space (`ThrowArcOverlay`'s parabola, the landing hop, the roll) and is driven by the controller each frame. Those callers keep handing this node the same two numbers they handed the sprite: `screen_position` (where the object is drawn, lifted off the floor by its flight) and `flight_px` (how far above its own ground point that is). The ground point under it is `screen_position + (0, flight_px)`; `Board3DLive.particle_origin()` turns the pair into the world point, height included, so nothing in the flight is re-derived. The object stands on its base at that point. It is turned about its CENTRE (`set_tumble`) and about the vertical (`yaw`), and its contact shadow lies on the ground under it, sharper and smaller as it nears the floor.

**Constants / tuning**
- `SHADOW_SHADER` = `"res://godot/shaders/ground_overlay3d.gdshader"`
- `SHADOW_LIFT` = `0.005`
- `SHADOW_SEGMENTS` = `12`

**Public vars**
- `var screen_position: Vector2 = Vector2.ZERO:`
- `var flight_px: float = 0.0:`
- `var yaw: float = 0.0:`

**Public API**
- `func setup_object(board: Node3D, path: String, rotation_deg: Vector3, fit_size: Vector3, surface_materials: Dictionary, default_material: String, shadow_half_gu: float) -> bool:`
- `func set_tumble(angle: float, axis: Vector3 = Vector3.RIGHT) -> void:`
- `func roll_axis_for(dir: Vector2) -> Vector3:`
- `func set_shadow(strength: float, softness: float, scale: float) -> void:`
- `func set_contrast(value: float) -> void:`
- `func repaint(paint_id: String) -> void:`
- `func set_override_material(material: Material) -> void:`
- `func model_height() -> float:`
- `func model_size() -> Vector3:`
- `func top_world_2d() -> Vector2:`
- `func model_point_world(p: Vector3) -> Vector3:`
- `func place_world(ground: Vector3, height: float) -> void:`

---

### `pack_draw.gd`

extends `"res://godot/scripts/geometry/aim_sequence.gd"` · 122 lines

`godot/scripts/geometry/pack_draw.gd`

> PackDraw: a weapon's draw when he wears no coat (Director, 2026-12-25: *"um gesto simples pra trás e pra baixo da mochila com a mão direita. A arma surge, como se ele estivesse pegando por baixo da mochila, já na pegada certa da mão direita, e segue pro HIP ou pro AIM"*). Every weapon has it with no timeline of its own: it is the weapon's own draw (`AimSequence`, its length, its stops, its feet) with other arms up to where that one holds the gun, the hip of a long gun, the aim or the grip of any other: the draw's own rest (the hand in the coat)   ->  the right hand under the pack, the gun appearing in it the key it passes half way from there        ->  that hand at his right side, the gun hanging from it and from the hold on it IS the weapon's own. The two arms are one pose each a figure, `carry_pistol_reach_pack` / `carry_pistol_lift_pack` (`carry_pose.gd`), with the fingers of the weapon's own hold; the left arm hangs. Until the hold the gun rides the right hand, exactly as that hand has it there. Put away, it is the same way back. No `class_name`, as `AimSequence`: preload it.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `UNDER` = `"pose_carry_pistol_reach_pack"`
- `BESIDE` = `"pose_carry_pistol_lift_pack"`
- `IDLE_T` = `90.0 / 24.0`
- `CHAIN` = `["RightShoulder", "RightArm", "RightForeArm", "RightHand"]`

**Public API**
- `func at(weight: float) -> Dictionary:`
- `func gun_bone() -> String:`
- `func shown_from() -> float:`
- `func way_round(weight: float) -> Animation:`

---

### `particle_math.gd`

`class_name ParticleMath` · extends `RefCounted` · 89 lines

`godot/scripts/geometry/particle_math.gd`

> ParticleMath — the one place a 2D particle's screen displacement becomes a world displacement. RENDER3D R3D-4e-1. Every VFX overlay simulates in 2D canvas pixels, and folds a particle's height into screen y (smoke "rises" by decreasing y). That is fine on a 2D board and wrong on a 3D one: with no world position a particle cannot be depth-tested, so it draws over a wall it is behind. R3D-WORLD: the POSITION basis is the BASE view's (`Board3DLive.lattice_basis()`), because the 2D simulation runs in the N lattice in every view; the SHAPE basis (a disc, a chip) is the live camera's, so it faces the eye. In view N the two are the same basis. The fix does NOT rewrite the simulation. A particle keeps its 2D state; it also remembers the 3D point it was emitted from (its ANCHOR) and the 2D point that anchor projects to. Its world position is then the anchor plus its 2D displacement carried across EXACTLY: - horizontal screen displacement → along the camera's right axis, ÷ px-per-unit; - vertical screen displacement   → straight UP in the world, ÷ (px-per-unit × cos 30°), because a vertical extent projects to cos(elevation) of its length on screen. Projected back through the camera the particle lands on the pixel the 2D path would have drawn, so the look is unchanged and only the DEPTH is new: a puff at the foot of a wall is behind the wall, and a plume that climbs above its top is in front of what is behind it.

**Constants / tuning**
- `COS_ELEVATION` = `0.8660254`
- `NO_FLOOR` = `Vector2(INF, INF)`
- `NO_ANCHOR` = `Vector3(INF, INF, INF)`

---

### `passage_query.gd`

`class_name PassageQuery` · 301 lines

`godot/scripts/geometry/passage_query.gd`

> PassageQuery — MATERIALS_MASTER_PLAN M3-2. "Can the agent get through this wall, and how?" PURE. It reads `Voxel.damage_state` and writes nothing — no caches, no signals, no side effects — so a prediction can ask it about a hypothetical world exactly the way the committed one is asked (PREDICTION_MASTER_PLAN's split: `build_plan()` is pure, `delta.commit()` is the only writer). THE RULE, Director 2026-08-21: > *"uma parede comum é feita de um par de slices, uma em cada GU anexas. Para > o agente passar agachado (ou transpor uma janela), é necessário que as duas > estejam desobstruídas. Se tiver 4 slices destruídas (2 pares empilhados), o > agente consegue entrar em pé."* ⚠️ THE UNIT THAT STACKS IS THE **STOREY**, not the voxel level, and that correction is the whole of M3-0. The Director's "slice" is *one storey of wall on one GU face* — this file calls it a **storey-face**. The code's `Slice` class is the WHOLE face across every storey (128 voxels at storey_count 2), a different object with the same name. Confusing the two is what made three earlier readings of this rule wrong. Checked, not transcribed: the baked agent is 222 px against `WALL_FLOOR_STEP_PX` 158 — **1.41 storeys tall**. A one-storey opening is 0.71 of him (crouch); two storeys is 1.41x (standing). ⚠️ THIS ANSWERS GEOMETRY, NOT REACHABILITY. `passage_class()` says an opening of a given size exists somewhere in this wall; it does NOT say the agent can stand in front of it. A hole two storeys up is a window, and whether he can reach it is the movement system's question — which is why `clear_storeys()` is public and returns WHICH storeys are open, rather than this file quietly deciding that only an opening at storey 0 counts. The Director's own wording covers both cases in one sentence (*"passar agachado (ou transpor uma janela)"*), so the distinction is real and is not this query's to make.

---

### `pick_math.gd`

`class_name PickMath` · extends `RefCounted` · 27 lines

`godot/scripts/geometry/pick_math.gd`

> PickMath — the pure geometry of picking (kept out of `Board3DLive`, which needs the autoloads and so cannot be loaded headless by a selftest).

---

### `pick_scene.gd`

extends `RefCounted` · 356 lines

`godot/scripts/geometry/pick_scene.gd`

> PickScene: a figure on his feet takes a small thing with his right hand and puts it in the pocket at his hip (MOVEMENT §11.3's I6). Its two reaches: from the floor ahead of him he goes down on the game's own kneel and bends after it; from a table or a desk before him he goes a step nearer, one foot or both as it is near or far, and bends over it. Either way he ends as he began, on his feet. With the pack on his back it goes there and not in his pocket, as his weapons do (Director, 2026-12-31): his arm takes the two poses they are put away by (`PackDraw`). Pure: a skeleton, his kneel's clip (its first frame is how he stands) and a point in, one animation out. It draws nothing and moves nobody; `PickUp` plays it. Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies, its hand and its pocket. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `LEFT` = `0`
- `RIGHT` = `1`
- `DOWN` = `[Vector2(0.0, 0.375), Vector2(0.0, 0.625)]`
- `BEND` = `[Vector2(0.05, 0.60), Vector2(0.25, 0.95)]`
- `OVER` = `[Vector2(0.08, 0.55), Vector2(0.28, 0.88)]`
- `ONTO` = `[Vector2(0.46, 0.72), Vector2(0.76, 1.04)]`
- `CLOSE` = `[Vector2(0.70, 0.84), Vector2(1.02, 1.16)]`
- `RAISE` = `[Vector2(0.84, 1.14), Vector2(1.16, 1.52)]`
- `UNBEND` = `[Vector2(0.92, 1.50), Vector2(1.20, 1.85)]`
- `UP` = `[Vector2(1.04, 1.44), Vector2(1.38, 2.005)]`
- `STOW` = `[Vector2(1.06, 1.58), Vector2(1.46, 2.04)]`
- `LET_GO` = `[Vector2(1.58, 1.68), Vector2(2.04, 2.14)]`
- `HANG` = `[Vector2(1.66, 2.06), Vector2(2.12, 2.52)]`
- `TO_SIDE` = `Vector2(0.0, 0.50)`
- `UNDER` = `Vector2(0.34, 0.84)`
- `OPENS` = `Vector2(0.84, 0.94)`
- `OUT` = `Vector2(0.94, 1.34)`
- `DOWN_AGAIN` = `Vector2(1.16, 1.70)`
- `LENGTH_S` = `[52.0 / FPS, 64.0 / FPS]`
- `DOWN_ALREADY` = `0.22`
- `ROUND` = `0.45`
- `LOOKS` = `0.3`
- `STEP_MOST` = `0.62`
- `BOTH_FROM` = `0.14`
- `BEHIND` = `0.10`
- `FOOT` = `0.3`
- `TOES_CLEAR` = `0.045`
- `GOES_WITH` = `0.6`
- `LIFT` = `0.03`
- `NEAR` = `0.11`
- `SINKS` = `[0.05, 0.01]`
- `PELVIS` = `0.4`
- `SHORT_OF` = `[Vector3(-0.035, 0.05, -0.05), Vector3(-0.035, 0.06, -0.03)]`
- `ASIDE_OF_HIM` = `0.057`
- `WAY_MOST` = `0.8`
- `STRAIGHT` = `0.25`
- `RAISED` = `Vector3(0.0, 0.10, -0.06)`
- `FINGERS` = `[Vector3(0.30, -0.35, 0.9), Vector3(0.30, -0.75, 0.6)]`
- `PALM` = `Vector3(1.0, -0.15, -0.1)`
- `THICK` = `0.026`
- `OPEN` = `0.05`
- `GRASP` = `0.62`
- `ELBOW` = `Vector3(-0.16, -0.10, -0.12)`
- `TURN` = `0.20`
- `ASIDE` = `[0.0, 0.22]`
- `LEAN_MOST` = `[1.1, 1.4]`
- `EASY` = `0.93`
- `HEAD_MOST` = `0.45`
- `FLOOR_MOST` = `0.12`
- `TABLE` = `Vector2(0.34, 0.66)`

**Public vars**
- `var error: String = ""`
- `var short: float = 0.0`
- `var low: int = 0`

**Public API**
- `func write(skeleton: Skeleton3D, kneel: Animation, thing: Vector3, edge: float, path: NodePath, pack: Array[Animation] = [], upright: Animation = null) -> Animation:`
- `func moments() -> Vector2:`

---

### `press_scene.gd`

extends `RefCounted` · 221 lines

`godot/scripts/geometry/press_scene.gd`

> PressScene: a figure on his feet puts his right forefinger on a point of the wall before him and pushes it: a button, a light switch, an alarm panel, a keypad (MOVEMENT §11.3's I1: one gesture solved to the object's point, never one per object). His left foot goes a short step nearer, his trunk goes after it, and all of it comes back to how he stood. Pure: a skeleton, the pose he stands in and a point in, one animation out. It draws nothing and moves nobody; `WallPress` plays it. Reckoned in the figure's own frame (+Z where he faces, +X his left, the floor at 0), in the 1 m figure's metres, on `TieScene`'s bodies: 22 bones, a Basis each. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `LEFT` = `0`
- `RIGHT` = `1`
- `STEP_IN` = `Vector2(0.0, 0.375)`
- `NEARER` = `Vector2(0.04, 0.55)`
- `RAISE` = `Vector2(0.10, 0.60)`
- `POINT` = `Vector2(0.12, 0.42)`
- `PUSH` = `Vector2(0.62, 0.72)`
- `HELD_TO` = `0.86`
- `OFF` = `Vector2(0.86, 1.0)`
- `LOWER` = `Vector2(0.94, 1.52)`
- `UNPOINT` = `Vector2(1.02, 1.40)`
- `BACK` = `Vector2(0.98, 1.56)`
- `STEP_OUT` = `Vector2(1.10, 1.50)`
- `LENGTH_S` = `1.625`
- `LOOKS` = `Vector2(0.0, 0.3)`
- `LOOKS_AWAY` = `Vector2(1.0, 1.4)`
- `STEP` = `0.075`
- `STEP_MOST` = `0.20`
- `NEAR_WALL` = `0.306`
- `TOES_CLEAR` = `0.045`
- `GOES_WITH` = `0.6`
- `LIFT` = `0.03`
- `HOVER` = `0.045`
- `TURN` = `0.24`
- `LEAN_MOST` = `0.5`
- `EASY` = `0.90`
- `ELBOW` = `Vector3(-0.12, -0.2, -0.12)`
- `HEAD_MOST` = `0.5`
- `LOW` = `0.56`
- `HIGH` = `0.87`
- `KNEE_LOW` = `0.25`
- `KNEE_HIGH` = `0.67`
- `OVER` = `0.72`
- `UNDER_SHOULDER` = `0.065`
- `KNEE_ELBOW` = `Vector3(-0.20, -0.20, -0.02)`
- `ROUND_SHOULDER` = `Vector3(-0.03, -0.02, 0.10)`
- `KNEE_SHORT` = `0.012`

**Public vars**
- `var error: String = ""`
- `var short: float = 0.0`

**Public API**
- `func write(skeleton: Skeleton3D, stand: Animation, button: Vector3, travel: float, path: NodePath, upright: Animation = null) -> Animation:`

---

### `prop_block.gd`

`class_name PropBlock` · extends `VoxelContainer` · 27 lines

`godot/scripts/geometry/prop_block.gd`

> Geometry Module — PropBlock: one destructible prop's solid voxel fill, one GU cell wide. R3D-PROPS Tier 1/2 (crates and other square props render through the SAME `VoxelStore` mechanism as a wall — this is that mechanism's container, mirroring Slice's minimal contract (id, material, voxels, dirty bookkeeping) since `VoxelStore._fill()` reads containers duck-typed, not by class: any object with those fields fills the same way. v1 scope matches `PropDef`'s own doc ("whole-storey granularity only"): one fixed material, a solid box, no per-voxel bitmask (PROP-01 Item 0-A defers that).

**Public vars**
- `var id: String`
- `var material: String`
- `var floor_level: int = -1`
- `var anchored: bool = false`

---

### `prop_fragment_sim.gd`

`class_name PropFragmentSim` · extends `RefCounted` · 471 lines

`godot/scripts/geometry/prop_fragment_sim.gd`

> PropFragmentSim — what a Tier 4 prop does in the half second after a blast, as pure deterministic maths. PROPS_TIER4_PLAN P2 / `ACTOR` D67. The prop has been voxelized (`PropVoxelizer`, board-size cubes that keep its shape). This moves those cubes: they fall from where the prop stood; the blast carves away the ones nearest it (by the ring weight) and pushes the rest outward; what is left lands, STACKS on the column under it, slumps downhill, and ends as a pile of charred cubes on the board's own voxel lattice. No Godot physics, no scene, no `randf()`: every roll is a hash of (seed, fragment), so the same blast on the same prop gives the same pile (a replay, a rotation and a test all see one answer). TIMED, NOT COUNTED. `advance(delta)` runs fixed 1/60 s steps of SIMULATED time, so 0.5 s is 0.5 s on a 30 fps handset (15 drawn frames) and on the desktop (30) alike; a long frame runs several steps, capped so a hitch can never spiral. SPACE. World units are GU (1.0 = one game unit; the board voxel is 1/8). `origin` is the world position of the prop's local (0, 0, 0): the floor, on a voxel boundary in X/Z, so a local cell index plus `origin / voxel` is the board's own voxel column.

**Constants / tuning**
- `GRAVITY` = `8.0`
- `STEP` = `1.0 / 60.0`
- `MAX_STEPS_PER_ADVANCE` = `8`
- `MAX_SIM_TIME` = `1.6`
- `SLIDE_TIME` = `0.07`
- `PUSH_SPEED` = `1.3`
- `PUSH_UP` = `1.2`
- `CHAR_TIME` = `0.30`
- `P_TONE` = `1`
- `P_JIT` = `2`
- `P_DESTROY` = `3`
- `P_VANISH` = `4`
- `P_DIR` = `5`
- `P_SPEED` = `6`
- `P_UP` = `7`
- `P_SX` = `8`
- `P_SY` = `9`
- `P_SZ` = `10`
- `P_SWAY` = `11`
- `P_SWAY_RATE` = `12`
- `P_SWAY_AXIS` = `13`
- `P_SLUMP` = `100`

**Public vars**
- `var count: int = 0`
- `var voxel: float = 0.125`
- `var origin: Vector3 = Vector3.ZERO`
- `var weight: float = 1.0`
- `var time: float = 0.0`
- `var wave_time: float = 0.06`
- `var hold: float = 0.0`
- `var release: PackedFloat32Array = PackedFloat32Array()`
- `var pos: PackedVector3Array = PackedVector3Array()`
- `var vel: PackedVector3Array = PackedVector3Array()`
- `var euler: PackedVector3Array = PackedVector3Array()`
- `var spin: PackedVector3Array = PackedVector3Array()`
- `var state: PackedInt32Array = PackedInt32Array()`
- `var zone: PackedInt32Array = PackedInt32Array()`
- `var level: PackedInt32Array = PackedInt32Array()`
- `var column: Array[Vector2i] = []`
- `var tone: PackedFloat32Array = PackedFloat32Array()`
- `var flat: PackedByteArray = PackedByteArray()`
- `var jitter: PackedFloat32Array = PackedFloat32Array()`
- `var vanish_at: PackedFloat32Array = PackedFloat32Array()`

**Public API**
- `func is_done() -> bool:`
- `func advance(delta: float) -> void:`
- `func step() -> void:`
- `func pile_records() -> Array:`
- `func vanished_count() -> int:`
- `func char_amount(i: int) -> float:`
- `func char_finished() -> bool:`
- `func rotation_of(i: int) -> Basis:`

---

### `prop_fragments3d.gd`

`class_name PropFragments3D` · extends `Node3D` · 271 lines

`godot/scripts/geometry/prop_fragments3d.gd`

> PropFragments3D — the voxel fragments of one broken prop, in ONE draw call, depth-tested, lit by the board's planes. PROPS_TIER4_PLAN P2 / `ACTOR` D67. While a `PropFragmentSim` runs, this node moves the cubes every frame; when the sim is done it keeps only the landed ones as a static pile. `make_pile()` builds the same thing from saved records (a checkpoint restore rebuilds the board and drops every node, so the pile is laid back from `Room._base_prop_piles`). ONE MultiMesh of a cube of the FRAGMENT lattice (the board voxel, 1/8 GU, divided by the prop's `division`; the sim says which), the `ShardField3D` precedent: `custom_aabb` set (a MultiMesh's bounds come from its base mesh, so without it every cube away from the node origin is culled). The material is the board's prop shader with `use_color`: the cell planes give it light and soot, the per-instance colour gives it the prop's material colour, each cube's small brightness variation and its charring. The colour is handed over in linear (vertex colour is linear, the shader's `albedo` is sRGB). COLOUR COMES FROM THE MATERIAL REGISTRY (`ACTOR` D66): each fragment carries the zone of the surface it came from, and a zone is a material id (`zone_materials[zone]`, resolved through the fallback chain). The node draws with the facade of the material most of its cubes are made of (one draw call, one texture): the others keep their own colour under that detail.

**Signals**
- `signal settled(records: Array)`
- `signal landed(records: Array)`

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/prop_mesh3d.gdshader"`
- `FLOATS_PER_INSTANCE` = `16`

**Public API**
- `func setup(board: Node3D, sim: PropFragmentSim, zone_materials: Array, rubble: bool = false) -> void:`
- `func is_finished() -> bool:`
- `func floor_y() -> float:`
- `func voxel_size() -> float:`
- `func finish_now() -> void:`

---

### `prop_mesh3d.gd`

`class_name PropMesh3D` · extends `Node3D` · 130 lines

`godot/scripts/geometry/prop_mesh3d.gd`

> PropMesh3D — a static prop as a real mesh on the 3D board. RENDER3D R3D-PROPS (`ACTOR` D65: static props are meshes, destructible ones are voxels — a destructible prop like `crate_full` already renders through the store, rule 8, no new path here). Lit the board's way (`prop_mesh3d.gdshader`, promoted from R3D-SPIKE-3D's measured spike): no Godot light, one cell-plane fetch, kept in sync by `Board3DLive.register_prop_light_material()`. Placement uses the same voxel-grid convention `Board3DLive._emit_quad()` uses for a TOP face: one world unit is `GeometryCoords.VOXELS_PER_UNIT_AXIS` voxels, and a level's top sits at `(level + 1 - ground_level)` world-Y units. A mesh's own local origin is assumed centred horizontally and resting on Y=0 (its base), so it is placed directly on the level's top face with no extra offset.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/prop_mesh3d.gdshader"`

**Public API**
- `func setup(board: Node3D, mesh: Mesh, cell: Vector2i, level: int, albedo: Color, mesh_half_height: float) -> void:`
- `func setup_model(board: Node3D, path: String, rotation_deg: Vector3, fit_size: Vector3, cell: Vector2i, level: int, surface_materials: Dictionary = {}, default_material: String = "generic") -> void:`
- `func build_model(board: Node3D, path: String, rotation_deg: Vector3, fit_size: Vector3, surface_materials: Dictionary = {}, default_material: String = "generic") -> Dictionary:`
- `func set_contrast(value: float) -> void:`
- `func repaint(paint_id: String) -> void:`

---

### `prop_model_fit.gd`

`class_name PropModelFit` · 139 lines

`godot/scripts/geometry/prop_model_fit.gd`

> PropModelFit — a prop model (glTF/GLB, or a plain box) fitted into its `mesh_size`: turned by `rotation_deg`, scaled uniformly to fit, standing on Y = 0 and centred on X/Z (so local X/Z = 0 is the cell's centre, a board-voxel boundary, and local Y = 0 is the floor). One answer, used by the thing that DRAWS the prop (`PropMesh3D.setup_model`) and by the thing that turns it into voxels (`PropVoxelizer`), so the two can never disagree about where the prop is. Cached per (path, rotation, fit size): a model is built once and every instance of it shares the parts (PROP_PIPELINE_PLAN §1b, several instances of one model). A part is {"mesh": Mesh, "xf": Transform3D}, `xf` already carrying the fit. `surfaces` is the name of the material each surface was authored with, in the order `PropVoxelizer` numbers its zones (across the parts).

---

### `prop_shadow.gd`

`class_name PropShadow` · 143 lines

`godot/scripts/geometry/prop_shadow.gd`

> PropShadow — a prop's contact shadow, built from its voxels (PROPS_TIER4_PLAN P6, `ACTOR` D68). THE SHAPE comes from the prop's own voxel set (the same kind of data `PropVoxelizer` gives a mesh prop and the store gives a voxel prop), so a table casts a tabletop and four thin legs, a crate a block, a pile a small heap. Each vertical run of voxels in a column is swept along the key light onto the floor (a parallelogram), rasterised into a small image (`TEXELS_PER_VOXEL` per voxel), blurred a hair for a soft edge, and drawn as ONE flat quad with `prop_shadow3d.gdshader`. No shadow maps, no per-frame work: the image is built when a prop appears and again only when its voxels change (a blast or a shot), and a prop that is gone takes its shadow with it. Coordinates are ABSOLUTE board voxels (x, y = UP, z), the same lattice as everything else: world = voxel / 8.

**Constants / tuning**
- `TEXELS_PER_VOXEL` = `2`
- `PAD_VOXELS` = `2`
- `KEY_DIR` = `Vector3(-0.45, 0.8, 0.4)`
- `SHADER_PATH` = `"res://godot/shaders/prop_contact_shadow3d.gdshader"`
- `LIFT` = `0.012`

---

### `prop_voxelizer.gd`

`class_name PropVoxelizer` · 212 lines

`godot/scripts/geometry/prop_voxelizer.gd`

> PropVoxelizer — turns any fitted model (`PropModelFit`) into board-size voxels, keeping its SHAPE. PROPS_TIER4_PLAN P1 / `ACTOR` D67. A voxel here is one board voxel (1/8 GU, `VOXELS_PER_UNIT_AXIS` per axis) divided by `division` (1, 2 or 4): the FRAGMENT lattice. A prop that is about to be destroyed does not have to obey the world's voxel size, so a thin table top and thin legs are rasterised on a finer lattice (division 4 = 1/32 GU = 5 cm) and still read as the table they were (Director, 2026-09-30). The lattice is the board's own, only subdivided: local X/Z = 0 is a voxel boundary at any division (a cell's centre is 4 x division voxels in) and local Y = 0 is a level boundary, so a cell index is the offset from the prop's cell centre / floor. METHOD. Every triangle marks each voxel whose box it overlaps (Akenine-Moller's separating-axis test, conservative: a leg thinner than a voxel is still a column). A table keeps its top plate and its legs because SURFACES are rasterised, not the bounding box. A cell takes the zone (the surface index across the model's parts) of the first triangle that marked it. The output is sorted (y, z, x), so the same model always gives the same bytes. Generic on purpose: it knows nothing about tables. Whatever a `mesh_tier 4` prop is, this is what its fragments are made from; a box (the placeholder, or a slot's generic) voxelizes to a box.

**Constants / tuning**
- `TOUCH_EPS` = `1.0e-4`
- `MAX_DIVISION` = `4`
- `FRAGMENT_BUDGET` = `900`
- `CELLS_PER_AREA` = `0.8`

---

### `quad_field3d.gd`

`class_name QuadField3D` · extends `RefCounted` · 185 lines

`godot/scripts/geometry/quad_field3d.gd`

> QuadField3D — many camera-facing rectangles on the 3D board, in ONE draw call, depth-tested. RENDER3D R3D-4e-3. The base of `CircleField3D` (discs) and the field for everything the VFX draw as a line or a polygon: spark and shrapnel streaks, rotated debris chips. A rectangle is a centre and two half-extent vectors in 2D SCREEN space; `ParticleMath` carries all three into the world, so a line is a thin rectangle and a chip is a rotated one, with no per-shape code. Everything `CircleField3D`'s header says holds here: one quad built once, only a transform and a colour per instance per frame, `custom_aabb` set (a MultiMesh's bounds come from its base mesh, and without the box every instance far from the origin is culled), instances draw in push order, and `priority` stands in for the 2D z-order between fields.

**Constants / tuning**
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `SHADER_RECT` = `"res://godot/shaders/particle_quad3d.gdshader"`
- `FLOATS_PER_INSTANCE` = `16`

**Public API**
- `func attach_rect(parent: Node3D, priority: int = 0) -> void:`
- `func begin(capacity: int, cam: Basis, px_per_unit: float, lattice: Variant = null) -> void:`
- `func begin_on_board(capacity: int) -> void:`
- `func push_axes(anchor_3d: Vector3, anchor_2d: Vector2, pos_2d: Vector2, ax_2d: Vector2, ay_2d: Vector2, color: Color) -> void:`
- `func push_line(anchor_3d: Vector3, anchor_2d: Vector2, p0_2d: Vector2, p1_2d: Vector2, width_px: float, color: Color) -> void:`
- `func flush() -> void:`
- `func clear() -> void:`
- `func live_count() -> int:`
- `func buffer() -> PackedFloat32Array:`

---

### `search_scene.gd`

extends `"res://godot/scripts/geometry/tie_scene.gd"` · 370 lines

`godot/scripts/geometry/search_scene.gd`

> SearchScene: the Agent searches a guard who lies, knocked out or dead, whatever pose he fell in (MOVEMENT §11.3's I5, 2027-01-01). He steps up beside him, goes down on the game's kneel, pats him down with both hands from his chest to his thigh, goes into a pocket of his that no arm lies over, takes what is there, looks at it, puts it away and gets up. On `TieScene`'s bodies, its way there and back and its hands: the man is read from his bones as they are, and only his trunk gives a little under the hands. Pure; `BodySearch` plays it. No `class_name`, as `TieScene`: preload it.

**Constants / tuning**
- `PickSceneRef` = `preload("res://godot/scripts/geometry/pick_scene.gd")`
- `TO_CHEST` = `[Vector2(-0.10, 0.30), Vector2(0.02, 0.42)]`
- `TO_WAIST` = `[Vector2(0.86, 1.10), Vector2(0.94, 1.18)]`
- `TO_LAST` = `[Vector2(1.56, 1.84), Vector2(1.62, 1.90)]`
- `TO_POCKET` = `Vector2(2.28, 2.62)`
- `INTO` = `Vector2(2.62, 2.86)`
- `FEELS` = `Vector2(2.86, 3.40)`
- `OUT_OF` = `Vector2(3.40, 3.62)`
- `TO_EYES` = `Vector2(3.56, 3.98)`
- `AWAY` = `Vector2(4.50, 4.95)`
- `LETS_GO` = `Vector2(4.95, 5.05)`
- `HANGS` = `Vector2(5.02, 5.40)`
- `STEADY_GOES` = `Vector2(3.70, 4.15)`
- `RISES` = `5.00`
- `RISES_PACK` = `AWAY.x + PickSceneRef.DOWN_AGAIN.y - KNEEL_S + 0.04`
- `PAT_S` = `0.22`
- `PATS` = `[[0.34, 0.60, 1.12, 1.34, 1.88], [0.46, 0.70, 1.20, 1.42, 1.92, 2.10]]`
- `PAT_UP` = `0.030`
- `ON_HIM` = `0.014`
- `DEEP` = `0.042`
- `LEAN` = `50.0`
- `LEAN_EYES` = `30.0`
- `ROCKS` = `0.022`
- `TUGS` = `0.055`
- `GRASP` = `0.58`
- `BENT` = `0.125`
- `BENT_OVER` = `0.62`
- `BENT_HEAD` = `0.25`

**Public vars**
- `var low: bool = false`
- `var in_the_way: float = 0.0`
- `var pocket_at: String = ""`

**Public API**
- `func setup(agent: Skeleton3D, guard: Skeleton3D, agent_lib: AnimationLibrary, guard_lib: AnimationLibrary, origin: Vector3) -> bool:`
- `func wears_pack(pack: Array[Animation]) -> bool:`
- `func places(side: float) -> Array[Vector3]:`
- `func plan(side: float, from: Vector3, from_yaw: float, to: Vector3, to_yaw: float) -> void:`
- `func moments() -> Vector2:`
- `func guard_at(t: float) -> Body:`
- `func agent_at(t: float, _on: Body, push: Vector3, _grips_at: Vector2) -> Body:`
- `func prepare(slice: Callable) -> void:`

---

### `shard_field3d.gd`

`class_name ShardField3D` · extends `RefCounted` · 135 lines

`godot/scripts/geometry/shard_field3d.gd`

> ShardField3D — the glass rain's shards on the 3D board, in ONE draw call, depth-tested. RENDER3D R3D-4e-4. The 3D twin of `ShardField`: a MultiMesh of quads, each carrying its shape's atlas cell in the instance custom data, so 3000 shards are one draw call. Unlike the other 3D fields it takes a WORLD position per shard, not an anchor + a 2D displacement: a shard travels between two real 3D points (its pane and its landing), and interpolating them in 3D puts it at the right depth all the way, where carrying a 2D displacement would drift a scattered landing off the floor it lands on. `custom_aabb` is set for the reason `CircleField3D`'s header gives: culling bounds come from the base mesh, so without the box every shard far from the origin is culled.

**Constants / tuning**
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `ShardShapes` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `SHADER_PATH` = `"res://godot/shaders/glass_shard_field3d.gdshader"`
- `FLOATS_PER_INSTANCE` = `20`

**Public API**
- `func attach(parent: Node3D, priority: int = 0) -> void:`
- `func detach() -> void:`
- `func begin_on_board(capacity: int) -> void:`
- `func push(pos: Vector3, size_px: float, rot: float, shape_index: int, color: Color, flip: bool = false, flop: bool = false, glint: float = 0.0) -> void:`
- `func flush() -> void:`
- `func live_count() -> int:`
- `func clear() -> void:`

---

### `shell_casings3d.gd`

`class_name ShellCasings3D` · extends `MultiMeshInstance3D` · 122 lines

`godot/scripts/geometry/shell_casings3d.gd`

> ShellCasings3D — the spent cases a firearm throws out (MOVEMENT, 2026-11-12). One per board, a child of it (board-local space, the space `Board3DLive.stand_height` answers in), made on the first shot (`of()`). A case is thrown from the gun's ejection port, up and to the shooter's right, spinning; it falls under gravity, bounces on what is under it (`stand_height`: the floor, a crater's bed, a crust) a couple of times, slides to a stop and STAYS, lying on its side. Every case, flying or lying, is one instance of a single `MultiMeshInstance3D` (one draw call; a lying case costs its 48-byte transform and nothing per frame). At `max_lying` the oldest is reused. The cases live as long as the board: a map load drops them (the checkpoint is HERITAGE T5's, built later). The physics is in METRES scaled to board units by the shooter (`units_per_m`, from the gun's own size), so a case falls at the figure's scale.

**Constants / tuning**
- `NODE_NAME` = `"ShellCasings"`
- `SHADER_PATH` = `"res://godot/shaders/actor_mesh3d.gdshader"`
- `BRASS` = `Color(0.78, 0.6, 0.26)`

**Public vars**
- `var case_length_m: float = 0.03`
- `var case_radius_m: float = 0.008`
- `var gravity_m: float = 9.8`
- `var restitution: float = 0.35`
- `var friction: float = 0.55`
- `var rest_speed_m: float = 0.25`
- `var max_lying: int = 256`

**Public API**
- `func eject(pos: Vector3, vel_m: Vector3, units_per_m: float) -> void:`

---

### `shot_projectiles3d.gd`

`class_name ShotProjectiles3D` · extends `Node3D` · 616 lines

`godot/scripts/geometry/shot_projectiles3d.gd`

> ShotProjectiles3D — the bodies a shot throws that are not a round's streak (MOVEMENT §11.6 step 5, Director 2026-11-17). One per board, a child of it (board-local space, which is the base space since rotation is camera-only), made on the first use (`of()`), like `ShellCasings3D`. Four kinds, chosen by the weapon row's `fx.projectile` (`WeaponDef`): · `dart`   — the model's own dart (`fx.part`) flies the whole way to the impact the shot resolved and BITES there, tip first. · `probes` — the taser's two probes fly on two wires, spark where they bite; the wires go, the probes stay. · `hook`   — the grapple's hook (`fx.part`) flies on its line, bites, holds, and is wound back to the muzzle; the caller's handle reads `winding` (the drum turns) and `done` (the hook is back on the gun). · `flare`  — a burning flare flies to the wall, drops to the floor at its foot, burns with its own glow and goes out (no light on the board: the Director's ruling). WEAPON D21's second amendment: decoration that STAYS. The impact was resolved before anything flies; nothing here decides it. The darts and probes are RECORDED (`records_for_save()` / `restore()`): the record is kept on every device and only drawing them follows `CosmeticDensity` (below `persist_min_factor` they go once their bite has been seen), so one save is one world on every handset. A dart whose wall voxel is destroyed falls to the floor and lies there (`on_voxel_destroyed`).

**Constants / tuning**
- `NODE_NAME` = `"ShotProjectiles"`
- `SHADER_PATH` = `"res://godot/shaders/actor_mesh3d.gdshader"`
- `WeaponRegistryRef` = `preload("res://godot/scripts/systems/destruction/weapon_registry.gd")`

**Public vars**
- `var dart_speed: float = 22.0`
- `var probe_speed: float = 20.0`
- `var hook_speed: float = 16.0`
- `var hook_hold_s: float = 0.45`
- `var hook_wind_speed: float = 9.0`
- `var flare_speed: float = 18.0`
- `var flare_burn_s: float = 6.0`
- `var bite_m: float = 0.02`
- `var gravity_m: float = 9.8`
- `var wire_life_s: float = 1.4`
- `var spark_life_s: float = 0.35`
- `var probe_spread_m: float = 0.05`
- `var line_radius_m: float = 0.006`
- `var wire_radius_m: float = 0.0035`
- `var flare_glow_m: float = 0.035`
- `var persist_min_factor: float = 0.7`
- `var persist_show_s: float = 2.0`

**Public API**
- `func launch_dart(def: WeaponDef, part: Node3D, from: Vector3, to: Vector3, normal: Vector3, host: Vector3i) -> bool:`
- `func launch_hook(def: WeaponDef, part: Node3D, from: Vector3, to: Vector3, muzzle: Callable, units_per_m: float) -> Dictionary:`
- `func launch_probes(def: WeaponDef, from: Vector3, to: Vector3, normal: Vector3, host: Vector3i, muzzle: Callable, units_per_m: float) -> bool:`
- `func launch_flare(def: WeaponDef, from: Vector3, to: Vector3, units_per_m: float) -> bool:`
- `func on_voxel_destroyed(grid_pos: Vector2i, level: int) -> void:`
- `func records_for_save() -> Array:`
- `func restore(records: Array) -> void:`
- `func stuck_count() -> int:`

---

### `slab.gd`

`class_name Slab` · extends `VoxelContainer` · 81 lines

`godot/scripts/geometry/slab.gd`

> Geometry Module — Slab: horizontal voxel container (floor, ceiling, interior) DESTRUCTION_MASTER_PLAN D1: the container sibling of Slice for the horizontal plane. A wall voxel belongs to a Slice which belongs to an Edge; a floor/ceiling voxel has no edge, so it gets this container instead — same dirty-count/TIC-skip contract as Slice, none of the edge-specific fields (face, edge_id). Floor, ceiling and interior cutaway are ONE class: a ceiling is a Slab at a different level/role, not a different type. See voxel.gd's Voxel._parent_container_id for why Voxel is shared unmodified between Slice and Slab, and why it points back by instance id rather than by reference. LEAK-CYCLE-01: a Slab owns its `voxels` strongly and they point back weakly, so dropping the Slab frees the whole cluster. Whoever builds a Slab must keep it alive for as long as its voxels are in use — SlabRegistry does that for every real Slab; a fixture that hands out voxels without their Slab has to anchor the Slab itself.

**Public vars**
- `var id: String`
- `var gu_cell: Vector2i`
- `var role: int`
- `var level: int`
- `var material: String`
- `var texture_anchor: Vector2i = Vector2i.ZERO`
- `var pane_id: String = ""`
- `var face: int = -1`

**Public API**
- `func total_voxel_count() -> int:`

---

### `slab_generator.gd`

`class_name SlabGenerator` · 76 lines

`godot/scripts/geometry/slab_generator.gd`

> Geometry Module — Slab Generator: creates Slabs and Voxels for one GU's horizontal footprint (floor/ceiling/interior). Mirrors SliceGenerator, but a Slab has no Edge to derive from — it's just a GU cell, a role and a level.

---

### `slab_registry.gd`

`class_name SlabRegistry` · 42 lines

`godot/scripts/geometry/slab_registry.gd`

> Geometry Module — Slab Registry: single source of truth for Slab containers DESTRUCTION_MASTER_PLAN D1. Mirrors EdgeRegistry's slice-half (get/all/dirty/ clear); no edge-linking half exists because Slab voxels have no edge to link to.

**Public API**
- `func register_slab(slab: Slab) -> void:`
- `func get_slab(id: String) -> Slab:`
- `func all_slabs() -> Array:`
- `func dirty_slabs() -> Array:`
- `func clear() -> void:`
- `func is_empty() -> bool:`

---

### `slice.gd`

`class_name Slice` · extends `VoxelContainer` · 66 lines

`godot/scripts/geometry/slice.gd`

> Geometry Module — Slice: wall segment on one face of one Gameplay Unit Identity reform: B-side slice carries gu_b, not gu_a Port from wall_slice.gd

**Public vars**
- `var id: String`
- `var gu_cell: Vector2i`
- `var face: int`
- `var edge_id: String`
- `var storey_count: int`
- `var start_storey: int`
- `var material: String`
- `var facade_id: String = ""`
- `var baked: bool = false`
- `var pane_id: String = ""`
- `var material_bands: Dictionary = {}`
- `var glass_class: int = GlassMaterials.CLASS_UNSET`

**Public API**
- `func has_material_bands() -> bool:`
- `func material_at(rel_level: int) -> String:`
- `func total_voxel_count() -> int:`

---

### `slice_generator.gd`

`class_name SliceGenerator` · 108 lines

`godot/scripts/geometry/slice_generator.gd`

> Geometry Module — Slice Generator: creates Slices and Voxels from Edges Port from room.gd _place_wall_voxels() and _voxel_slice_positions() logic

---

### `small_thing3d.gd`

extends `Node3D` · 34 lines

`godot/scripts/geometry/small_thing3d.gd`

> A small thing that lies about for the Agent to take: a can. A stand-in for the models, which are `PROP_PIPELINE_PLAN`'s, so that the gesture has something to close on (MOVEMENT §11.3, I6). Its origin is its middle; metres, scaled by who puts it down. No `class_name`: preload it.

**Constants / tuning**
- `RADIUS` = `0.035`
- `TALL` = `0.12`

**Public vars**
- `var cell := Vector2i.ZERO`
- `var step := Vector2i.ZERO`
- `var edge: float = 0.0`

---

### `soft_sheet3d.gd`

`class_name SoftSheet3D` · extends `Node3D` · 560 lines

`godot/scripts/geometry/soft_sheet3d.gd`

> SoftSheet3D — a soft roof (cloth) falling under gravity: the draw of one `SoftSheetSim`, in ONE draw call. ROOF_MASTER_PLAN v0.28. The simulation owns a COARSE node grid; this node uploads its positions every frame as a tiny float texture (one texel a node, `nodes`) and a fine mesh (a vertex per `step` voxels) is put on the bicubic surface through them in the vertex shader (`soft_sheet3d.gdshader`): the cost per frame is the sim's step plus ~170 texels, never a skinned mesh in GDScript. The mesh covers the roof's voxel columns (a column the roof did not have is not drawn), its colour is the tone each roof voxel had at the release (the board's light and soot, baked in), its texture the material's facade mapped as the board maps a roof's top face. It is HIDDEN until `reveal()`: the roof's voxels leave the board in a remesh a frame or two after the sheet is built, and the cloth must appear in the very frame the chunks swap (`Room.release_roof_sheet`), or the roof would show twice or not at all. THREADED (`skin.threaded`, the dev flag `SOFT_SHEET_THREAD`): ONE long task on the `WorkerThreadPool` steps the sim back to back for as long as real time is owed (the main thread says how many steps real time has earned; the worker publishes a copy of each finished step under a mutex), and the frame draws the last published step interpolated over one step. The frame never waits for the sim; if a step costs more than its own simulated time (the Moto: 35 ms against 33 ms with 6 iterations) the cloth falls in slow motion, the frame rate does not move. Off, the steps run in `_process`. COST IS MEASURED HERE: every step the sim runs is timed, and when it settles one `[SOFT-SHEET]` line says how many, how long each took on average and at worst (the number the Moto round reads), and how many frames the cloth was alive.

**Signals**
- `signal settled()`

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/soft_sheet3d.gdshader"`
- `BURN_SECONDS` = `1.4`
- `CUSTOM_FLAGS` = `(Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)`

**Public API**
- `func setup(board: Node3D, sim: SoftSheetSim, skin: Dictionary, group: SoftSheetGroup = null) -> void:`
- `func reveal() -> void:`
- `func show_at_rest(burning: bool = false, finished: bool = false) -> void:`
- `func show_settled() -> void:`
- `func is_resting() -> bool:`
- `func sim() -> SoftSheetSim:`
- `func set_revealed(revealed: bool) -> void:`
- `func covers_any_gu(gus: Dictionary) -> bool:`
- `func current_positions() -> PackedFloat64Array:`
- `func is_wall() -> bool:`
- `func covers_any_column(columns: Dictionary) -> bool:`
- `func is_done() -> bool:`
- `func sample(x: float, z: float) -> Vector3:`
- `func covers(cell: Vector2i) -> bool:`
- `func column_point(cell: Vector2i) -> Vector3:`
- `func is_settled() -> bool:`
- `func scorch(at: Vector3, radius: float, strength: float) -> int:`

---

### `soft_sheet_group.gd`

`class_name SoftSheetGroup` · extends `RefCounted` · 296 lines

`godot/scripts/geometry/soft_sheet_group.gd`

> SoftSheetGroup — the cloths one blast lets go, stepped TOGETHER and stitched where they touch. ROOF_MASTER_PLAN v0.43 (Director, 2026-10-17: "pano em contato com pano gruda (costura)"): a quitanda's roof and its three walls are one piece of cloth sewn along the seams, not four sheets that fall on their own. Each sheet keeps its own `SoftSheetSim` (a grid, its own banded factor); the group steps them all, and after drives the SEAMS: a boundary node of a later sheet (a wall's top edge) is tied to the nearest point of an earlier sheet's boundary (the roof's rim), so the two edges stay one edge. A seam is ONE-WAY: the earlier sheet is the master, the later sheet's sewn nodes are KINEMATIC (`SoftSheetSim.make_kinematic`: pinned in its solve, moved here before every step), so it hangs from the rim instead of fighting it and a roof and its walls settle together. The wall's weight does not load the roof. THE WORKER lives here (it used to live in `SoftSheet3D`): ONE long task on the `WorkerThreadPool` steps the whole group back to back for as long as real time is owed and publishes a copy of every sheet's last step under a mutex; each `SoftSheet3D` draws its own sheet's copy. A lone sheet is a group of one.

**Public vars**
- `var sims: Array = []`
- `var seams: Array = []`

**Public API**
- `func add(sim: SoftSheetSim) -> int:`
- `func index_of(sim: SoftSheetSim) -> int:`
- `func sew(tolerance: float = -1.0) -> int:`
- `func step() -> void:`
- `func settle_now(max_seconds: float = 10.0, speed: float = 0.10, hold: float = 0.4) -> int:`
- `func is_settled() -> bool:`
- `func sim_time() -> float:`
- `func advance(delta: float) -> int:`
- `func alpha() -> float:`
- `func start() -> void:`
- `func stop() -> void:`
- `func owe(seconds: float) -> void:`
- `func snapshot() -> Dictionary:`

---

### `soft_sheet_rest_cache.gd`

`class_name SoftSheetRestCache` · extends `RefCounted` · 116 lines

`godot/scripts/geometry/soft_sheet_rest_cache.gd`

> SoftSheetRestCache — the settled node positions of the cloths at rest, kept between runs (ROOF_MASTER_PLAN v0.45). A cloth that stands in the world from the first frame is settled at load (`SoftSheetSim.settle_now`, 80-350 ms of worker time each on the handsets). The result is a pure function of the sheet's setup (its grid, its pins, the walls round it, the material's numbers and the sim's own version), so it is computed once per device and read back afterwards: a level with many cloths (tents) loads without simulating any of them. A key that no longer matches (a map edit, a preset change, a new sim) simply misses and the sheet is settled again: nothing is ever invalidated by hand. `SOFT_REST_CACHE=0` turns it off. The file is a cache, never state: delete it freely.

**Constants / tuning**
- `SIM_VERSION` = `3`
- `PATH` = `"user://soft_sheet_rest_v1.bin"`
- `MAX_ENTRIES` = `512`

---

### `soft_sheet_sim.gd`

`class_name SoftSheetSim` · extends `RefCounted` · 759 lines

`godot/scripts/geometry/soft_sheet_sim.gd`

> SoftSheetSim — a roof of cloth as a grid of nodes under gravity, as pure deterministic maths. ROOF_MASTER_PLAN v0.28 (the bending study, `tools/research/cloth_lab/`): one node per grid point, three springs (STRETCH keeps the lengths, SHEAR keeps the diagonals, BEND resists three nodes in a row leaving a straight line), solved with PROJECTIVE DYNAMICS (Bouaziz et al. 2014), implicit Euler. The bend energy `1/2 w |a - 2b + c|^2` is quadratic in the positions, so a stiff bend is solved exactly in a GLOBAL linear step (one fixed banded matrix, factored once); only the lengths are iterated, locally. XPBD was tried first and is WRONG for bending (a 65-node strip came out 60x too soft); the lab's `validate_pd.py` holds the proof, and the selftest holds the same two gates (a clamped strip against the exact discrete beam, a hung chain against the catenary). ORIENTATION (ROOF_MASTER_PLAN v0.43): the sheet need not be a horizontal roof. `basis_u` / `basis_v` (unit vectors, default +x / +z) say where node index `i` and `j` run; a VERTICAL wall hangs with `basis_u` along the wall and `basis_v` pointing DOWN, so row 0 is its top. Gravity is still -y: for a wall it lies in the sheet's plane, so a perfectly planar sheet could never buckle (symmetry); the free nodes of an oriented sheet start a hair out of plane (`BUCKLE_SEED`), deterministically. SPACE. World units are GU (1.0 = one game unit; the board voxel is 1/8), y up, `origin` = the world position of node (0, 0), nodes at `origin + (i * hx, 0, j * hz)` at rest (the sheet is flat and horizontal when it is released: a roof). Mass density is 1, so a node weighs `hx * hz` and `GRAVITY` is the only force. The material is ONE length, `lb` = the elastogravity length `(B / weight-per-area)^(1/3)`: canvas ~ 0.12 GU. NODES ARE COARSE (about one per 0.33 GU): a literal node per voxel costs ~0.5 s a step in GDScript; the skin (`SoftSheet3D`) draws the voxel resolution. No Godot object is touched here: it runs on any thread. FIXED STEPS (`STEP`, 1/30 s of SIMULATED time): `advance(delta)` runs whole steps, so the result at a given simulated time does not depend on the frame rate (the draw interpolates between the last two steps, `positions_lerped`). No randomness anywhere: the same sheet falls the same way.

**Constants / tuning**
- `MAX_STEPS_PER_ADVANCE` = `2`
- `SOLID_REACH` = `8`
- `DIVERGED_SPEED` = `200.0`

**Public vars**
- `var nx: int = 0`
- `var nz: int = 0`
- `var hx: float = 0.125`
- `var hz: float = 0.125`
- `var origin: Vector3 = Vector3.ZERO`
- `var basis_u: Vector3 = Vector3(1, 0, 0)`
- `var basis_v: Vector3 = Vector3(0, 0, 1)`
- `var oriented: bool = false`
- `var time: float = 0.0`
- `var floor_y: float = 0.0`
- `var pos: PackedFloat64Array = PackedFloat64Array()`
- `var prev: PackedFloat64Array = PackedFloat64Array()`
- `var vel: PackedFloat64Array = PackedFloat64Array()`
- `var pinned: PackedByteArray = PackedByteArray()`
- `var diverged: bool = false`

**Public API**
- `func make_kinematic(nodes: PackedInt32Array) -> void:`
- `func is_inside_solid(p: Vector3) -> bool:`
- `func has_solid_near(p: Vector3, radius: float) -> bool:`
- `func is_deep_in_solid(p: Vector3, depth: float) -> bool:`
- `func node_position(i: int, j: int) -> Vector3:`
- `func advance(delta: float) -> int:`
- `func alpha() -> float:`
- `func is_settled() -> bool:`
- `func restore(positions: PackedFloat64Array) -> bool:`
- `func settle_now(max_seconds: float = 6.0, speed: float = 0.10, hold: float = 0.4) -> int:`
- `func positions_lerped(a: float, out: PackedFloat32Array) -> void:`
- `func step() -> void:`

---

### `swing_trail3d.gd`

`class_name SwingTrail3D` · extends `MeshInstance3D` · 60 lines

`godot/scripts/geometry/swing_trail3d.gd`

> SwingTrail3D — the streak a special blow leaves along the way of the club (Director, 2026-12-23): a ribbon between the club's head and its middle, over the last stretch it covered, flat colour, thinning to nothing. A child of the figure in world space; `follow` feeds it once a frame while the blow lasts.

**Constants / tuning**
- `LASTS_S` = `0.14`
- `BETWEEN` = `5`
- `SPECIAL` = `Color(0.62, 0.22, 0.95)`

**Public API**
- `func follow(head: Vector3, middle: Vector3, on: bool, delta: float) -> void:`

---

### `tie_scene.gd`

extends `RefCounted` · 872 lines

`godot/scripts/geometry/tie_scene.gd`

> TieScene: the zip ties put on a guard who lies knocked out, whatever pose he fell in and whoever he is (MOVEMENT §4.2, 2026-12-31). No clip of its own: his trunk stays as it fell, and his limbs are solved to one place on his own body, the wrists behind his back (on his belly when he lies on it) and the ankles together. The Agent steps up beside him, goes down on the game's kneel, brings each arm in with a hand on it, pulls the tie, steps along him to the feet, does the same there, gets up and steps away. Pure: two skeletons and a few places in, three animations out (`agent`, `leave`, `guard`). It draws nothing and moves nobody; `ZipTies` plays them. Everything is reckoned in one frame: the world's axes, from the point on the floor under the guard's cell, in the Agent's own metres (the 1 m figure). A body is 22 bones, a Basis each in that frame; fingers and toes keep what they had. No `class_name`, as `AimSequence`: preload it.

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `BONES` = `["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]`
- `PARENT` = `[-1, 0, 1, 2, 3, 4, 3, 6, 7, 8, 3, 10, 11, 12, 0, 14, 15, 16, 0, 18, 19, 20]`
- `HIPS` = `0`
- `SPINE` = `1`
- `SPINE1` = `2`
- `SPINE2` = `3`
- `NECK` = `4`
- `HEAD` = `5`
- `ARM` = `[7, 11]`
- `LEG` = `[14, 18]`
- `OUT` = `[1.0, -1.0]`
- `FPS` = `24.0`
- `KNEEL_FRAMES` = `15`
- `KNEEL_S` = `KNEEL_FRAMES / FPS`
- `REACH` = `Vector2(KNEEL_S - 0.1, KNEEL_S + 0.35)`
- `REACH_LATE` = `0.2`
- `ARM_FIRST` = `Vector2(KNEEL_S + 0.35, KNEEL_S + 1.05)`
- `ARM_SECOND` = `Vector2(KNEEL_S + 0.65, KNEEL_S + 1.35)`
- `BOTH` = `[Vector2(KNEEL_S + 1.2, KNEEL_S + 1.5), Vector2(KNEEL_S + 4.2, KNEEL_S + 4.45)]`
- `FETCH` = `[Vector2(KNEEL_S + 1.35, KNEEL_S + 2.1), Vector2(KNEEL_S + 4.3, KNEEL_S + 4.9)]`
- `LOOP` = `[Vector2(KNEEL_S + 2.05, KNEEL_S + 2.55), Vector2(KNEEL_S + 4.85, KNEEL_S + 5.2)]`
- `PULL` = `[Vector2(KNEEL_S + 2.5, KNEEL_S + 3.0), Vector2(KNEEL_S + 5.15, KNEEL_S + 5.55)]`
- `FREE` = `[Vector2(KNEEL_S + 2.9, KNEEL_S + 3.2), Vector2(KNEEL_S + 9.0, KNEEL_S + 9.1)]`
- `MOVE` = `Vector2(KNEEL_S + 3.0, KNEEL_S + 3.75)`
- `LEGS` = `Vector2(KNEEL_S + 3.8, KNEEL_S + 4.35)`
- `BACK` = `Vector2(KNEEL_S + 5.5, KNEEL_S + 5.875)`
- `WORK_S` = `KNEEL_S * 2.0 + 5.875`
- `CLOSED` = `[ [[0.2, 0.1], [0.38, 0.9], [1.2, 0.9], [1.32, 0.35], [1.5, 0.95], [2.95, 0.95], [3.1, 0.1], [3.74, 0.1], [3.9, 0.9], [4.2, 0.9], [4.3, 0.4], [4.45, 0.95], [5.55, 0.95], [5.7, 0.2]], [[0.5, 0.1], [0.68, 0.9], [1.35, 0.9], [1.46, 0.15], [1.7, 0.2], [1.8, 1.0], [2.95, 1.0], [3.08, 0.1], [3.74, 0.1], [3.9, 0.9], [4.3, 0.9], [4.4, 0.15], [4.58, 0.2], [4.66, 1.0], [5.55, 1.0], [5.7, 0.2]]]`
- `FIST` = `[62.0, 72.0, 45.0]`
- `OPEN` = `0.75`
- `PALM` = `0.045`
- `THICK` = `0.032`
- `HAND_TURN` = `0.30`
- `WRIST_MOST` = `1.15`
- `SHOE_AHEAD` = `0.18`
- `REACH_ARM` = `0.27`
- `REACH_NEAR` = `0.19`
- `PUSH_MOST` = `0.24`
- `BEND_TURN` = `0.15`
- `STEP_LEN` = `0.30`
- `STEP_S` = `9.0 / FPS`
- `LIFT` = `0.035`
- `BODY_CLEAR` = `0.22`
- `GIRTH` = `{1: 0.075, 2: 0.075, 3: 0.08, 4: 0.06, 5: 0.07, 14: 0.06, 18: 0.06, 15: 0.05, 19: 0.05, 16: 0.035, 20: 0.035, 8: 0.03, 12: 0.03, 9: 0.03, 13: 0.03}`

**Public vars**
- `var error: String = ""`
- `var work_s: float = WORK_S`
- `var behind: bool = true`
- `var step_s: float = 0.0`
- `var leave_at: float = 0.0`
- `var worst_reach: float = 0.0`
- `var worst_at := Vector2.ZERO`

**Public API**
- `func places(side: float) -> Array[Vector3]:`
- `func better_side() -> float:`
- `func setup(agent: Skeleton3D, guard: Skeleton3D, agent_lib: AnimationLibrary, guard_lib: AnimationLibrary, origin: Vector3) -> bool:`
- `func plan(side: float, from: Vector3, from_yaw: float, to: Vector3, to_yaw: float) -> void:`
- `func way_lengths() -> Vector2:`
- `func ways() -> Array[PackedVector3Array]:`
- `func guard_at(t: float) -> Body:`
- `func agent_at(t: float, on: Body, push: Vector3, grips: Vector2) -> Body:`
- `func prepare(slice: Callable) -> void:`
- `func write(leave_shift: Vector3, path: NodePath, guard_path: NodePath, slice: Callable) -> Dictionary:`
- `func tie_place(ankles: bool) -> Transform3D:`
- `func tie_times(which: int) -> Vector2:`

---

### `tripo_figure.gd`

`class_name TripoFigure` · extends `RefCounted` · 995 lines

`godot/scripts/geometry/tripo_figure.gd`

> TripoFigure — what the game needs to wear a Tripo Agent (MOVEMENT MV-4, `ACTOR` D85 / D91 / D94 / D95; first slice 2026-11-05). ONE AUTHORITY for the two readers of a Tripo Agent: `ActorMesh3D` (an actor on the board) and `ActorViabilityBench` (the handset measurement). Both dress the figure the same way and play the same clips, so a measurement is of what the game draws. THE FIGURE is `AGENT_<FIG>[_LIGHT].glb` (`ModelPaths.agent_rig()`) (`build_agents.sh`): 65 Mixamo joints, a 1 m figure facing +Z, each garment its own piece. The DRESSED set hides the pieces `tripo_dress` leaves beside their coat-cut variants; the coat is drawn two-sided, carries its emblem (D95) and is pushed by the legs (D94). THE CLIPS come from the bank (`ASSETS/ANIMATIONS/bank/<figure>/<id>.glb`, `tripo_anim_bank.py`), which stores ROTATIONS plus the Hips' translation divided by the hip height (MOVEMENT §1.3). `bank_clip()` is the one place that decodes that: the Hips back in the figure's own metres, IN PLACE (the clip's straight travel taken out, the sway and the bob kept), the travel of one pass of the clip kept as its `travel_m` metadata, which is what the game walks a clip by (one pass per `travel_m` of ground: no slide). The bank is held out of the APK (`export_presets.cfg`), so the clips the game plays are written once per figure into one `AnimationLibrary` (`GAME_LIBRARY`) by `godot/scripts/tools/tripo_game_clips.gd`, loaded once and shared by every actor of that figure (MOVEMENT §6: one library, one skeleton).

**Constants / tuning**
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `AimSequenceRef` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `TripoWallLeanRef` = `preload("res://godot/scripts/geometry/tripo_wall_lean.gd")`
- `FIGURES` = `["female", "male"]`
- `UNDRESSED_PIECES` = `["Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt", "Body_Hair", "Icosphere"]`
- `DRESSED_ONLY_PIECES` = `["Outfit_Coat", "Outfit_Hat", "Body_Hair_Hat", "Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated"]`
- `STAND_HEIGHT_M` = `1.96`
- `WORLD_SCALE` = `STAND_HEIGHT_M / 1.6`
- `FRONT_YAW` = `PI`
- `COAT_SHADER_PATH` = `"res://godot/shaders/actor_coat3d.gdshader"`
- `EMBLEM_ID` = `"emblem_police"`
- `UNDER_COAT_PIECES` = `["Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated"]`
- `UNDER_COAT` = `0.05`
- `UNDER_COAT_FROM` = `Vector4(0.0, 0.025, 0.6, 0.72)`
- `SHEEN` = `{"Outfit_Coat": [0.15, 6.0], "Outfit_Hat": [0.09, 6.0], "Outfit_Shoes": [0.45, 18.0]}`
- `OWN_DRESS` = `"uniform"`
- `DRESSES` = `{ OWN_DRESS: {"maps": {}, "coat": true}, "black": {"maps": {"Outfit_Shirt": "shirt_black", "Outfit_Tie": "tie_black", "Outfit_Belt": "belt_black", "Outfit_Trousers": "trousers_black", "Body_Hands": "hands_black"}, "coat": false}, }`
- `COVER_BACK` = `{"female": {OWN_DRESS: 0.10, "black": 0.16}, "male": {OWN_DRESS: 0.10, "black": 0.16}}`
- `PACK_FILE` = `"BACKPACK_%s.glb"`
- `PACK_PIECE` = `"Outfit_Backpack"`
- `PACK_BUMP_SHAPE` = `&"PackBump"`
- `OWN_MAP_META` = `&"own_map"`
- `OWN_SHADER_META` = `&"own_shader"`
- `TWO_SIDED_PIECES` = `["Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt", "Outfit_Buckle", "Body_Hands", PACK_PIECE]`
- `MIXAMO_PREFIXES` = `["mixamorig:", "mixamorig_", ""]`
- `BANK_CLIP` = `"res://ASSETS/ANIMATIONS/bank/%s/%s.glb"`
- `GAME_LIBRARY` = `"res://ASSETS/ANIMATIONS/game/agent_%s.res"`
- `GAME_CLIPS` = `["idle", "walk", "run"]`
- `IDLE_VARIANTS` = `["standing_relax", "fold_arms", "scratch", "look_around"]`
- `POSE_PREFIX` = `"pose_"`
- `FINGER_BONES` = `[ "LeftHandIndex1", "LeftHandIndex2", "LeftHandMiddle1", "LeftHandMiddle2", "LeftHandPinky1", "LeftHandPinky2", "LeftHandRing1", "LeftHandRing2", "LeftHandThumb1", "LeftHandThumb2", "RightHandIndex1", "RightHandIndex2", "RightHandMiddle1", "RightHandMiddle2", "RightHandPinky1", "RightHandPinky2", "RightHandRing1", "RightHandRing2", "RightHandThumb1", "RightHandThumb2", ]`
- `POSES` = `{ "draw_pistol": {"clip": "fire", "time": 0.5, "bones": FINGER_BONES, "props": ["pistol"], "two_hand_aim": {"reach": 0.07, "height": -0.075, "gap": 0.05, "pole": 0.9, "hand_pitch": 50.0}}, "aim_pistol": {"clip": "fire", "time": 0.5, "bones": FINGER_BONES, "props": ["pistol"], "two_hand_aim": {"reach": 0.255, "height": 0.02, "gap": 0.044, "pole": 0.4}}, ## The Director's in-between (2026-11-09), two fifths of the way from the draw to the aim: his file when he has posed it, else this plain blend. "mid_pistol": {"between": ["draw_pistol", "aim_pistol"], "at": 0.4}, ## Derived, never posed or stored (`_between_pose`): that in-between with the front foot off the floor (`lift`: the rig's own units, Blender's metres on the 1 m figure); `travel` = the stops the foot goes between. "step_pistol": {"between": ["mid_pistol", "aim_pistol"], "at": 0.0, "travel": ["draw_pistol", "aim_pistol"], "foot": "LeftFoot", "lift": 0.02}, }`
- `CARRY_HOLDS` = `["two_low", "two_high", "one_up", "one_down", "shoulder", "hip", "low"]`
- `STOW_PLACES` = `["belt", "armpit", "front", "back", "pack"]`
- `GUN_HOLDS` = `["sneak", "low"]`
- `STEP_MIN_TRAVEL` = `0.02`
- `WALL_PREFIX` = `"wall_"`
- `LEAN_PREFIX` = `"lean_"`
- `WALL_IDS` = `["back", "back_foot", "back_pockets", "side", "back_armed", "back_foot_armed", "side_armed"]`
- `WALL_SECONDS` = `4.0`
- `WALL_SIZES` = `{"female": {"": 1.0}, "male": {"": 1.0, "_tall": 1.1}}`
- `WALL_REFERENCE_SECONDS` = `90.0 / 24.0`
- `POSE_FILE` = `"res://ASSETS/ANIMATIONS/poses/%s/%s.json"`
- `LIBRARY_NAME` = `&"bank"`
- `HIPS` = `"Hips"`
- `TRAVEL_META` = `&"travel_m"`
- `LOOP_CLOSE_S` = `{"run": 1.0 / 30.0}`
- `CLIP_FILE` = `"res://ASSETS/ANIMATIONS/sequences/%s/%s.json"`
- `TURN_CLIPS` = `["turn_right", "turn_left", "half_turn_right", "half_turn_left"]`
- `ONE_SHOT_CLIPS` = `["swing_right_club_25", "club_hit_back", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6", "swing_right_club_25_low", "club_hit_front", "club_ko_front", "club_ko_front_2", "club_ko_front_3", "choke_agent", "choke_guard", "choke_guard_f", "choke_leave_back", "choke_leave_left", "choke_leave_right", "choke_agent_side", "choke_guard_side", "choke_guard_side_f", "choke_agent_side_r", "choke_guard_side_r", "choke_guard_side_r_f", "choke_agent_from_right", "choke_agent_from_left", "choke_guard_from_right", "choke_guard_from_left", "choke_guard_from_right_f", "choke_guard_from_left_f", "choke_guard_t", "choke_guard_f_t", "choke_guard_side_t", "choke_guard_side_f_t", "choke_guard_side_r_t", "choke_guard_side_r_f_t", "choke_guard_from_right_t", "choke_guard_from_right_f_t", "choke_guard_from_left_t", "choke_guard_from_left_f_t", "choke_agent_w", "choke_agent_side_w", "choke_agent_side_r_w", "choke_agent_from_right_w", "choke_agent_from_left_w", "choke_agent_on", "choke_agent_w_on", "choke_leave_left_on", "choke_leave_right_on", "choke_guard_on", "choke_guard_f_on", "choke_guard_t_on", "choke_guard_f_t_on", "snap_agent", "snap_agent_l", "snap_agent_from_left", "snap_agent_from_right", "snap_guard", "snap_guard_f", "snap_guard_l", "snap_guard_l_f", "snap_guard_from_left", "snap_guard_from_left_f", "snap_guard_from_right", "snap_guard_from_right_f", "snap_guard_t", "snap_guard_f_t", "snap_guard_l_t", "snap_guard_l_f_t", "snap_guard_from_left_t", "snap_guard_from_left_f_t", "snap_guard_from_right_t", "snap_guard_from_right_f_t", "snap_fall_1", "snap_fall_2", "snap_fall_3", "snap_fall_4", "snap_fall_5", "snap_fall_6", "snap_fall_1_l", "snap_fall_2_l", "snap_fall_3_l", "snap_fall_4_l", "snap_fall_5_l", "snap_fall_6_l", "snap_fall_1_t", "snap_fall_2_t", "snap_fall_3_t", "snap_fall_4_t", "snap_fall_5_t", "snap_fall_6_t", "snap_fall_1_l_t", "snap_fall_2_l_t", "snap_fall_3_l_t", "snap_fall_4_l_t", "snap_fall_5_l_t", "snap_fall_6_l_t"]`
- `FOOTED_CLIPS` = `{ "run_start": {"next": "run"}, "run_stop_l": {"prev": "run", "prev_frame": 21, "next": "idle", "next_frame": 90}, "run_stop_r": {"prev": "run", "prev_frame": 14, "next": "idle", "next_frame": 90}, ## the walk's passages (2026-11-14): one start and one stop per figure (a walk cycle is exactly one GU, so every walk ends in the same phase) "walk_start": {"next": "walk"}, "walk_stop": {"prev": "walk", "prev_frame": 22, "next": "idle", "next_frame": 90}, ## the crouch (2026-11-15): idle frame 90 -> kneeling on the right knee; its last frame is HELD (the crouch pose, CrouchFix on) ## ("meet": its joints start where the idle's are and reach the authored ones by the end: the female's idle was remade after her kneel was) "crouch": {"prev": "idle", "prev_frame": 90, "hold": true, "meet": true}, ## rising from the crouch into the run (2026-11-15): the crouch's last frame (index 15 of 24 fps) -> the run's contact; must come AFTER "crouch" (its prev) "crouch_run": {"prev": "crouch", "prev_frame": 15, "next": "run"}, "crouch_walk": {"prev": "crouch", "prev_frame": 15, "next": "walk"}, ## the stealth walk's, made from the walk's (`sneak_gait.gd`) "sneak_start": {"next": "sneak"}, "sneak_stop": {"prev": "sneak", "prev_frame": 22, "next": "idle", "next_frame": 90}, "crouch_sneak": {"prev": "crouch", "prev_frame": 15, "next": "sneak"}, ## the crouched walk, off his knee and back onto it (`creep_gait.gd`) "crouch_creep": {"prev": "crouch", "prev_frame": 15, "next": "creep"}, "creep_stop": {"prev": "creep", "prev_frame": 14, "next": "crouch", "next_frame": 15}, }`
- `GAIT_LOOPS` = `["sneak", "creep"]`
- `HELD_PROPS` = `{"grenade": "frag_grenade"}`

---

### `tripo_pose_kit.gd`

`class_name TripoPoseKit` · extends `RefCounted` · 334 lines

`godot/scripts/geometry/tripo_pose_kit.gd`

> TripoPoseKit — authoring a POSE for a Tripo Agent in code, from where the hands go (MOVEMENT, 2026-11-08). No clip, no credit. A pose is a handful of bone rotations (`TripoFigure.POSES`, laid over the playing clip by `ActorAimPose3D`). Some come from a bank clip frame (the fingers' grip); the ARMS are SOLVED: given where each wrist goes and how each hand is turned, a two-bone IK (law of cosines, an elbow pole) gives the upper arm and the forearm, and the hand takes the asked orientation. Everything is computed on the rig's REST data by plain forward kinematics (skeleton space: +Z the front, +X the figure's left, +Y up), not on a posed node: the Skeleton3D caches its global poses and a headless tool cannot trust them, and the math is checkable against numbers. The twist of each bone about its own axis is kept from the IDLE pose: the elbow's bend-plane normal, measured on the idle arm and carried in each bone's local frame, is laid onto the new bend plane (a TRIAD), so a bent arm never rolls the way a shortest-arc rotation would.

**Constants / tuning**
- `SIDES` = `["Right", "Left"]`
- `MIXAMO_PREFIXES` = `["mixamorig:", "mixamorig_", ""]`

---

### `tripo_wall_lean.gd`

`class_name TripoWallLean` · extends `RefCounted` · 352 lines

`godot/scripts/geometry/tripo_wall_lean.gd`

> TripoWallLean — the way a standing figure goes to the wall it is about to lean on (MOVEMENT, 2026-12-22), from the Director's words: *"ele dobre um pouco o tronco pra frente, solta o peso do quadril ir pra trás, e inclina até bater a bunda e logo em seguida as costas na parede"*. The feet stay where they stand, in the middle of the GU: only the hips travel. Built in code from two poses, the idle's frame 90 and the wall pose (`poses/<fig>/wall_<id>.json`, a pose of the Director's hand included), when the game set is made (`TripoFigure.build_library`), so there is no file of it: move the pose and the way there moves with it. The way back is this clip played BACKWARDS. THE BACK: the trunk bows, the hips go back faster and faster as high as the leg that bears lets them, the seat meets the wall (`touch`), the trunk rolls up onto it (`settle`), and only then the free foot and the arms take their places. The seat's point (`wall.seat`, in the Hips' own frame) stays ON the wall while the pelvis rolls. THE SIDE: the right foot takes the weight, the body tips over it to the shoulder's touch, the left foot crosses.

**Constants / tuning**
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `REFERENCE_S` = `90.0 / 24.0`
- `BACK` = `{ "touch": 0.92, "settle": 1.20, "flat": [0.04, 0.42], "free": [1.20, 1.82], "arms": [0.70, 1.66], "length": 1.875, "hips": [[0.0, 0.0], [0.52, 11.0], [0.92, 7.0], [1.20, 0.0]], "chest": [[0.0, 0.0], [0.56, 21.0], [0.92, 17.0], [1.20, 0.0]], "head": [[0.0, 0.0], [0.40, -7.0], [0.92, -9.0], [1.18, 0.0], [1.29, -5.0], [1.58, 0.0]], }`
- `SIDE` = `{ "touch": 0.98, "settle": 0.98, "flat": [0.02, 0.34], "free": [0.92, 1.50], "arms": [0.34, 1.26], "length": 1.625, "hips": [[0.0, 0.0], [0.50, 2.0], [0.98, 0.0]], "chest": [[0.0, 0.0], [0.50, 4.0], [0.98, 0.0]], "head": [[0.0, 0.0], [0.50, 3.0], [0.98, 0.0]], }`
- `SPINE_SHARE` = `{"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}`
- `HEAD_SHARE` = `{"Neck": 0.45, "Head": 0.55}`
- `HANG` = `0.8`
- `AHEAD_DEG` = `13.0`
- `STRAIGHTEST` = `0.9992`
- `STEP_UP` = `0.046`
- `STEP_OUT` = `0.050`
- `SOLE_UP` = `0.030`
- `HANDS_CROSSED` = `Vector3(0.0, 0.0, 0.075)`
- `HANDS_POCKET` = `Vector3(0.045, 0.030, 0.050)`
- `ELBOWS_ASIDE` = `1.1`
- `BREATH` = `[[0.0, 0.0], [0.38, 1.0], [0.44, 1.0], [0.90, 0.0], [1.0, 0.0]]`
- `BREATH_KEYS` = `16`
- `BREATH_CHEST_DEG` = `0.9`
- `BREATH_SHOULDERS_DEG` = `1.4`

---

### `vision_cone3d.gd`

`class_name VisionCone3D` · extends `MeshInstance3D` · 162 lines

`godot/scripts/geometry/vision_cone3d.gd`

> VisionCone3D — a guard's vision, drawn as a translucent beam that leaves his EYES and runs forward to the reach of the cone (Director, 2026-12-13: "o cone de visão na realidade não sai do chão, e sim dos olhos"; the x-ray / laser look, in the grenade aim dome's LEDs). Until then it was a fan painted on the floor (RENDER3D R3D-4c). PEGGED TO THE EYES (Director, 2026-12-23: "dar um peg no cone [...] pra ele ficar vinculado diretamente aos olhos"): it starts where they are and goes where they look, read off the head as it is drawn, in the same frame (`ActorMesh3D.eyes_moved`); nothing eases that. What eases is only how far and how wide he sees when his state changes. THE SHAPE: a flat top at eye height running forward, a lower face sloping from the eyes to the floor at the reach, and the far end between them. It is depth-tested: walls cover it. As his eyes go down to the floor the top comes down with them, the reach and the width close to a leaning guard's (`GuardEnemy.beam_size`) and the lower face lands nearer his feet: the far end is then the patch he looks at. Appearance only, the guard's own numbers: `beam_size`, and the walls that cut it (`clear_to`). Detection does not read this node.

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/vision_beam3d.gdshader"`
- `GROUND_LIFT` = `0.02`
- `FALLBACK_EYE_HEIGHT` = `0.9`
- `EASE_RATE` = `9.0`
- `FLOOR_FROM` = `deg_to_rad(8.0)`
- `FLOOR_AT` = `deg_to_rad(18.0)`
- `FLOOR_NEAR` = `0.45`
- `RAY_STEP` = `deg_to_rad(3.0)`
- `TOP_SHOW` = `0.8`
- `BOTTOM_SHOW` = `1.0`
- `END_SHOW` = `0.55`
- `SIDE_SHOW` = `0.7`

**Public API**
- `func setup(board: Node3D, guard: GuardEnemy) -> void:`

---

### `voxel.gd`

`class_name Voxel` · 227 lines

`godot/scripts/geometry/voxel.gd`

> Geometry Module — Voxel: thin index wrapper over one claim in VoxelStore RENDER3D R3D-1d: Voxel used to duplicate every field VoxelStore now packs. Since R3D-1c closed with all five readers on the store, that duplication was ~191 MB on the Moto for nothing the store didn't already answer. Voxel keeps its exact public surface (grid_pos, level, visible, damage_state, ..., set_damage(), set_visible()) so every existing caller (room.gd, agent_shot_controller.gd, blast_calculator.gd, glass_crack.gd, Slice/Slab/JunctionColumn) is unchanged — only what sits behind that surface moved to VoxelStore's packed arrays, addressed by `claim`.

**Public vars**
- `var grid_pos: Vector2i`
- `var level: int`
- `var dirty: bool:`
- `var claim: int = -1`
- `var visible: bool:`
- `var damage_state: int:`
- `var damage_is_blast: bool:`
- `var damage_carved_side: int:`
- `var damage_variant: int:`
- `var damage_substrate: int:`

**Public API**
- `func container_id() -> int:`
- `func set_visible(v: bool) -> void:`
- `func set_damage(new_state: int, from_blast: bool = false, carved_side: int = CarvedSide.NONE, variant: int = 0, substrate: int = 0) -> void:`
- `func clear_dirty() -> void:`

---

### `voxel_board.gd`

`class_name VoxelBoard` · extends `Node2D` · 2728 lines

`godot/scripts/geometry/voxel_board.gd`

> Geometry Module — VoxelBoard: the state of the voxel board that the 3D board (`Board3DLive`) draws. It renders nothing. Its levels are a registry (`level_origin()`, `level_z_index()`, `voxel_world_position()`), it owns the light and soot cell planes and their application, it turns dirty voxels into `voxel_destroyed`, and it keeps the glass crack / rim / shard-pile records the 3D board mirrors. Until R3D-END (2026-09-25) it was `VoxelRenderer`, a `TileMapLayer` renderer; this rename came after the 2D board was deleted (END-0 to END-6) and changed no behaviour. Extends Node2D so the 2D overlays that still parent to it keep working.

**Signals**
- `signal voxel_destroyed(grid_pos: Vector2i, level: int, material_id: String)`

**Constants / tuning**
- `GlassOpening` = `preload("res://godot/scripts/systems/destruction/glass_opening.gd")`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `IMPACT_DECAL_MATERIALS` = `["concrete", "metal", "stone", "wood", "brick"]`
- `IMPACT_DECAL_VARIANTS` = `3`
- `DAMAGE_SUBSTRATE_VARIANTS` = `3`
- `IMPACT_FLOOR_MATERIAL` = `"earth"`
- `IMPACT_CRACK_MATERIALS` = `["concrete", "stone", "brick"]`
- `FLOOR_DEPTH_DIM` = `[1.0, 0.82, 0.62, 0.46, 0.34]`
- `LIGHT_BUCKET_COUNT` = `12`
- `FACE_SOOT_CODE_CLEAN` = `172`
- `FACE_SOOT_CODE_COUNT` = `216`
- `_CellPlaneStoreScript` = `preload("res://godot/scripts/systems/cell_plane_store.gd")`
- `BUCKET_UNWRITTEN` = `_CellPlaneStoreScript.BUCKET_UNWRITTEN`
- `GlassCrackParamsClass` = `preload("res://godot/scripts/systems/destruction/glass_crack_params.gd")`
- `CRAZE_MASK_TEXELS_PER_VOXEL` = `6`
- `FloorPile3DRef` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`
- `PatchDecal3DRef` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`
- `DebrisPileRef` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`
- `DEBRIS_ART_FALLBACK` = `"wood"`
- `PropMesh3DRef` = `preload("res://godot/scripts/geometry/prop_mesh3d.gd")`
- `GLASS_OCC_MAX_SIDE` = `128`

**Public vars**
- `var glass_occ_hold: Dictionary = {}`
- `var PropDefClass = preload("res://godot/scripts/systems/prop_def.gd")`
- `var debug_nudge: Vector2 = Vector2.ZERO`
- `var render_frame_budget_ms: float = 200.0`

**Public API**
- `func release_glass_occ_hold() -> void:`
- `func has_level(level: int) -> bool:`
- `func level_keys() -> Array:`
- `func wall_level_keys() -> Array:`
- `func ground_plane_level() -> int:`
- `func relative_level(level: int) -> int:`
- `func top_wall_level() -> int:`
- `func setup(visual_grid_offset: Vector2, wall_base_z_index: int = 10) -> void:`
- `func voxel_world_position(grid_pos: Vector2i, level: int) -> Vector2:`
- `func level_origin(level: int) -> Vector2:`
- `func level_z_index(level: int) -> int:`
- `func get_max_voxel_z_index() -> int:`
- `func get_walked_cell_count() -> int:`
- `func memory_census(label: String) -> void:`
- `func apply_debug_nudge(delta: Vector2) -> void:`
- `func register_geometry(registry: EdgeRegistry, junction_columns: Array = []) -> void:`
- `func register_block_levels(_gu_cell: Vector2i, start_level: int, storey_span: int, _material_name: String) -> void:`
- `func build_occupancy(predict_destroyed: Dictionary = {}) -> Dictionary:`
- `func build_occupancy_live(changes: Array[Vector3i]) -> Dictionary:`
- `func build_occupancy_live_erasing(predict: Dictionary, changes: Array[Vector3i], erased: Array[Vector3i]) -> Dictionary:`
- `func columns_with_structure() -> Dictionary:`
- `func note_external_write(level: int, cell: Vector2i) -> void:`
- `func apply_light_field(field) -> void:`
- `func apply_light_field_cells(field, cells: Dictionary) -> void:`
- `func begin_light_apply_job(field, cells: Dictionary) -> void:`
- `func step_light_apply_job(budget_us: int) -> bool:`
- `func finish_light_apply_job() -> void:`
- `func placed_keys_in_gus(gus: Array) -> Array:`
- `func write_fire_cell(field, key: Vector3i) -> bool:`
- `func apply_light_field_gus(field, gus: Array) -> void:`
- `func process_dirty(registry: EdgeRegistry) -> void:`
- `func process_dirty_slabs(registry: SlabRegistry) -> void:`
- `func process_dirty_async(registry: EdgeRegistry, states: Array = []) -> void:`
- `func process_dirty_slabs_async(registry: SlabRegistry, states: Array = []) -> void:`
- `func reset_cell_planes() -> void:`
- `func begin_bucket_journal() -> void:`
- `func end_bucket_journal() -> Dictionary:`
- `func cell_bucket_at(level: int, cell: Vector2i) -> int:`
- `func cell_plane_image(level: int) -> Image:`
- `func cell_plane_levels() -> Array:`
- `func cell_soot_at(level: int, cell: Vector2i) -> int:`
- `func flush_cell_soot() -> int:`
- `func prefetch_glass_crack_sheet(sheet_id: String, variant: int) -> void:`
- `func glass_crack_covering(pane_id: String, run: int, level: int) -> int:`
- `func spawn_glass_crack(spec: Dictionary) -> int:`
- `func spawn_glass_craze(spec: Dictionary) -> int:`
- `func spawn_floor_shard_pile(level: int, cell: Vector2i, count: int, variant: int) -> bool:`
- `func set_pile_board3d(board: Node3D) -> void:`
- `func set_patch_board3d(board: Node3D) -> void:`
- `func place_patch_demo(cell: Vector2i, level: int) -> void:`
- `func set_debris_pile_board3d(board: Node3D) -> void:`
- `func warm_debris_pile(material_id: String) -> void:`
- `func place_debris_piece(id, center: Vector2, level: int, material_id: String, variant: int, tint: Color, rot: float = 0.0) -> void:`
- `func place_prop_demo(board: Node3D, prop_id: String, cell: Vector2i, level: int) -> void:`
- `func clear_floor_shards() -> void:`
- `func floor_shard_pile_count() -> int:`
- `func floor_shard_pile3d_count() -> int:`
- `func count_glass_shards() -> int:`
- `func glass_crack_records() -> Array:`
- `func glass_applied_openings() -> Array:`
- `func glass_craze_count() -> int:`
- `func clear_glass_cracks() -> void:`
- `func clear_glass_rim_cells() -> void:`
- `func set_glass_crack_hole_cut(v: float) -> void:`
- `func glass_crack_hole_cut() -> float:`
- `func note_glass_erased(level: int, cell: Vector2i) -> void:`
- `func refresh_glass_crack_occupancy() -> int:`
- `func refresh_craze_opening_masks() -> int:`
- `func note_glass_erased_for_rim(level: int, cell: Vector2i) -> void:`
- `func refresh_glass_rims() -> int:`
- `func apply_glass_remnant_at(level: int, cell: Vector2i, shape_id: String, anchor_mask: int, _flop: bool) -> bool:`
- `func claim_glass_opening(level: int, cell: Vector2i, opening_id: String) -> void:`
- `func apply_glass_opening_at(level: int, cell: Vector2i, opening_id: String) -> int:`
- `func glass_cell_present(level: int, cell: Vector2i) -> bool:`
- `func erase_glass_cell(level: int, cell: Vector2i) -> bool:`
- `func register_slab(slab: Slab, apply: bool = true) -> Array:`
- `func reveal_floor_slab(slab: Slab, apply: bool = true) -> Array:`
- `func register_slab_solid(slab: Slab) -> void:`
- `func register_fixed_level(gu_cell: Vector2i, level: int, apply: bool = true) -> Array:`
- `func register_prop(gu_cell: Vector2i, start_storey: int, prop_def) -> void:`
- `func prop_blocks() -> Array[PropBlock]:`
- `func prop_gus() -> Array:`
- `func register_vox_prop(gu_cell: Vector2i, start_storey: int, prop_def, build: Dictionary) -> void:`
- `func register_mesh_prop(gu_cell: Vector2i, start_storey: int, prop_def) -> void:`
- `func mesh_props() -> Array[MeshPropInstance]:`
- `func clear() -> void:`

---

### `voxel_container.gd`

`class_name VoxelContainer` · extends `RefCounted` · 252 lines

`godot/scripts/geometry/voxel_container.gd`

> Geometry Module — VoxelContainer: what `Slice`, `Slab`, `JunctionColumn` and `PropBlock` share, the voxels and their dirty count. R3D-CLAIMS C2. A container used to OWN every `Voxel` object it generated, for the life of the board: ~296 000 of them on PLAYGROUND, ~990 B each on the Moto (~270 MB of a 1.30 GB peak). Since R3D-1d a `Voxel` holds no state (its fields are read and written through `VoxelStore`, by `claim`), so the object is only a handle, and a handle can be made again when someone asks for it. A container therefore has two modes: FULL (the default, and every fixture): `_voxels` holds the objects, exactly as before. A selftest that builds a container with `container.voxels.append(Voxel.new(...))` is in this mode and never leaves it. RELEASED (a live board, after `VoxelStore.build(..., release_objects = true)`): the objects are gone; `_sparse` has one slot per claim, null until `voxel_at(i)` makes the handle (cached, so a claim keeps ONE object: a Dictionary keyed by `Voxel` stays consistent). `voxels` converts the container to FULL, reusing the handles it already made, for the readers that walk a whole container; `Stats` counts those, so a reader that walks the whole board shows up as a number, not as ~270 MB. R3D-CLAIMS C4 adds a third mode BEFORE the store exists, so the generators make no object at all: CELLS (what `SliceGenerator`, `SlabGenerator` and `JunctionColumn` fill, through `add_cell()`): `_cells` holds x, y, level per voxel, 12 B each instead of an object (~4.3 us to make, ~990 B to keep on the Moto). `VoxelStore._fill()` reads them and the container goes straight to RELEASED. A reader that asks for `voxels` BEFORE the store is built converts the container to FULL (the objects it always had) and `Stats.from_cells` counts it, so a build-time reader that walks the board shows as a number. A reader that wants one claim asks `voxel_at(i)`; one that wants a count asks `voxel_count()`; one that wants the whole container (a blast over an affected slice) reads `voxels`, as it always did.

**Public vars**
- `var dirty_count: int = 0`
- `var voxels: Array[Voxel]:`

**Public API**
- `func add_cell(x: int, y: int, level: int) -> void:`
- `func voxel_count() -> int:`
- `func cells_packed() -> PackedInt32Array:`
- `func has_cells_only() -> bool:`
- `func voxel_at(i: int) -> Voxel:`
- `func cell_at(i: int) -> Vector3i:`
- `func is_released() -> bool:`
- `func claim_offset() -> int:`
- `func release_voxels(offset: int, ordinal: int) -> void:`
- `func bind_claims(offset: int, ordinal: int) -> void:`
- `func increment_dirty() -> void:`
- `func decrement_dirty() -> void:`
- `func clear_all_dirty() -> void:`

---

### `wall_button3d.gd`

extends `Node3D` · 62 lines

`godot/scripts/geometry/wall_button3d.gd`

> A button on a wall: a plate and a cap that goes in. A stand-in for the model, which is `PROP_PIPELINE_PLAN`'s, so that a press has something to push (MOVEMENT §11.3, I1). Its origin is on the wall's face, +Z out of the wall; metres, scaled by who puts it up. No `class_name`: preload it.

**Constants / tuning**
- `PLATE` = `Vector3(0.12, 0.16, 0.02)`
- `CAP_RADIUS` = `0.034`
- `CAP_OUT` = `0.022`
- `TRAVEL` = `0.014`
- `OFF` = `Color(0.72, 0.09, 0.07)`
- `ON` = `Color(0.16, 0.70, 0.24)`

**Public vars**
- `var on: bool = false`
- `var step := Vector2i.ZERO`
- `var cell := Vector2i.ZERO`

**Public API**
- `func face() -> Vector3:`
- `func push() -> void:`
- `func release() -> void:`

---

### `wall_visit.gd`

`class_name WallVisit` · extends `RefCounted` · 160 lines

`godot/scripts/geometry/wall_visit.gd`

> WallVisit — a guard's visit to a wall, passage after passage (MOVEMENT, 2026-12-22, the Director's photos and words): he stands into the idle's stance, turns on the spot until the wall is where his pose wants it (a quarter, or half a turn at once), leans, and stays until he is told to leave; then he comes off it by the same way and turns back to where he was looking, or stays as the wall had him facing (alarmed, struck). No jump anywhere: every passage starts and ends on the idle's frame 90, and a turn made is the body's own yaw from the next frame on. It knows clips by name and by how long they last, nothing of skeletons, rooms or turns of the game: `step()` once a frame, then `clip` at `t` with the body turned by `yaw`. The owner (`ActorMesh3D`) plays it, says when he leaves (the guard's own decision, `GuardEnemy.lean_step`), and drops it when something else takes the body.

**Constants / tuning**
- `IDLE` = `"idle"`
- `TURN_CLIPS` = `{1: "turn_left", -1: "turn_right", -2: "half_turn_right"}`
- `IDLE_T` = `90.0 / 24.0`
- `HURRY` = `1.7`

**Public vars**
- `var stage: Stage = Stage.SETTLE`
- `var clip: String = IDLE`
- `var t: float = IDLE_T`
- `var yaw: float = 0.0`

**Public API**
- `func begin_leaning(at: float) -> void:`
- `func leave(fast: bool) -> void:`
- `func stay_turned() -> void:`
- `func turned_by() -> float:`
- `func heading() -> float:`
- `func has_hands() -> bool:`
- `func step(delta: float) -> void:`

---

### `world_canvas3d.gd`

`class_name WorldCanvas3D` · extends `RefCounted` · 242 lines

`godot/scripts/geometry/world_canvas3d.gd`

> WorldCanvas3D — a 2D overlay's drawing that has HEIGHT (a tracer, a throw arc, a lamp), as world geometry on the 3D board. R3D-WORLD. `GroundCanvas3D` lifts what lies on the floor; it cannot place a point above it, because a 2D canvas point folds height into screen y and the floor beneath it is lost. The overlays that draw in the air already know that floor (a muzzle is above the agent's feet, an arc sample above the lerp of its two ground ends), so they hand this canvas the pair and it asks the board for the world point: `Board3DLive.particle_origin()`, the VFX's own rule, through the BASE view's basis (`lattice_basis()`), so the point is world state and stays put when the view turns. LINES are ribbons `width_px` wide (2D canvas pixels, as the 2D call took them) turned to face the LIVE camera; they are rebuilt when the view changes (`Board3DLive.view_changed` asks the owner to redraw). Depth-tested by default, so a wall hides what is behind it; `on_top` draws over everything, the way the 2D overlay did.

**Constants / tuning**
- `SHADER` = `"res://godot/shaders/ground_overlay3d.gdshader"`
- `CIRCLE_SEGMENTS` = `24`

**Public API**
- `func attach(board: Node3D, owner: CanvasItem, priority: int = 0, on_top: bool = false) -> void:`
- `func detach() -> void:`
- `func begin() -> void:`
- `func end() -> void:`
- `func clear() -> void:`
- `func begin_empty() -> void:`
- `func lift(point_2d: Vector2, floor_2d: Vector2) -> Vector3:`
- `func line(a: Vector3, b: Vector3, color: Color, width_px: float) -> void:`
- `func polyline(points: PackedVector3Array, color: Color, width_px: float) -> void:`
- `func disc(centre: Vector3, radius_px: float, color: Color) -> void:`
- `func polygon(points: PackedVector3Array, color: Color) -> void:`
- `func ring(centre: Vector3, radius_px: float, color: Color, width_px: float) -> void:`
- `func up(px: float) -> Vector3:`
- `func begin_screen(anchor3: Vector3, anchor2: Vector2) -> void:`
- `func screen_axes() -> Array[Vector2]:`
- `func draw_colored_polygon(points: PackedVector2Array, color: Color) -> void:`
- `func draw_line(from: Vector2, to: Vector2, color: Color, width: float = 1.0, _antialiased: bool = false) -> void:`
- `func draw_polyline(points: PackedVector2Array, color: Color, width: float = 1.0, _antialiased: bool = false) -> void:`

---

## navigation/

### `guard_pathfinder.gd`

`class_name GuardPathfinder` · 80 lines

`godot/scripts/navigation/guard_pathfinder.gd`

---

### `movement_overlay.gd`

`class_name MovementOverlay` · extends `Node2D` · 312 lines

`godot/scripts/navigation/movement_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `BLUE_LINE` = `Color(0.25, 0.70, 1.0, 0.90)`
- `ORANGE_LINE` = `Color(1.0, 0.60, 0.20, 0.95)`
- `PERIMETER_INSET_DISTANCE` = `6.0`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`
- `CoverShields3DRef` = `preload("res://godot/scripts/geometry/cover_shields3d.gd")`

**Public vars**
- `var ground_size: Callable = Callable()`
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var origin_cell: Vector2i = Vector2i(-9999, -9999)`
- `var max_path_cost: int = 0`
- `var extra_cost: Callable = Callable()`
- `var cover_reader: Callable = Callable()`
- `var world_revision: Callable = Callable()`

**Public API**
- `func setup(offset: Vector2, points_per_ap: int = 3) -> void:`
- `func set_blocked_cells(cells: Array[Vector2i]) -> void:`
- `func set_blocked_edges(edges: Array[Dictionary]) -> void:`
- `func set_blocked_edge_keys(keys: Dictionary) -> void:`
- `func rebuild(start_cell: Vector2i, new_max_path_cost: int) -> void:`
- `func clear_overlay() -> void:`
- `func set_highlight_ap(ap: int) -> void:`
- `func set_remaining_ap(ap: int) -> void:`
- `func is_reachable(cell: Vector2i) -> bool:`
- `func get_cost(cell: Vector2i) -> int:`
- `func get_ap_cost(cell: Vector2i) -> int:`
- `func build_path_to(target: Vector2i) -> Array[Vector2i]:`
- `func set_board3d(board: Node3D) -> void:`

---

### `path_preview.gd`

`class_name PathPreview` · extends `Node2D` · 87 lines

`godot/scripts/navigation/path_preview.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `PREVIEW_LINE` = `Color(1.0, 0.79, 0.18, 0.95)`
- `PREVIEW_FILL` = `Color(1.0, 0.76, 0.20, 0.22)`
- `TARGET_LINE` = `Color(1.0, 0.45, 0.10, 0.95)`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var visual_offset: Vector2 = Vector2.ZERO`

**Public API**
- `func setup(offset: Vector2) -> void:`
- `func set_path(cells: Array[Vector2i], ap_cost: int) -> void:`
- `func clear_path() -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

## overlays/

### `aim_bubble_overlay.gd`

`class_name AimBubbleOverlay` · extends `Node2D` · 390 lines

`godot/scripts/overlays/aim_bubble_overlay.gd`

**Constants / tuning**
- `SEG_STRIDE` = `6`
- `SEG_AXIS_X` = `0`
- `SEG_POS` = `1`
- `SEG_SPAN_MIN` = `2`
- `SEG_SPAN_MAX` = `3`
- `SEG_Z_MIN` = `4`
- `SEG_Z_MAX` = `5`
- `MAX_SEGMENTS` = `32`
- `SHADER_DIR` = `"res://godot/shaders/"`
- `WARM_FRAMES` = `3`

**Public vars**
- `var dome_color: Color = Color(1.0, 0.66, 0.30, 1.0)`
- `var grid_alpha: float = 0.45`
- `var grid_line_width: float = 2.4`
- `var lat_ring_count: int = 5`
- `var long_meridian_count: int = 12`
- `var wall_grid_alpha: float = 0.60`
- `var wall_grid_step_gu: float = 0.25`
- `var wall_search_margin: float = 1.0`
- `var shell_segments: int = 64`
- `var shell_rings: int = 16`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func show_dome(center: Vector2, radius_gu: float, center_gu: Vector2i, wall_height_edges: Dictionary) -> void:`
- `func clear() -> void:`

---

### `blast_wireframe_overlay.gd`

`class_name BlastWireframeOverlay` · extends `Node2D` · 147 lines

`godot/scripts/overlays/blast_wireframe_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `LINE_COLOR` = `Color(1.0, 0.15, 0.15, 0.9)`
- `LINE_WIDTH` = `3.0`
- `PERIMETER_INSET_DISTANCE` = `6.0`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var ring_fill_alphas: PackedFloat32Array = PackedFloat32Array([0.34, 0.22, 0.13])`

**Public API**
- `func setup(visual_grid_offset: Vector2) -> void:`
- `func show_footprint(cells, ring_by_cell: Dictionary = {}) -> void:`
- `func clear() -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `ceiling_prop_overlay.gd`

`class_name CeilingPropOverlay` · extends `Node2D` · 58 lines

`godot/scripts/overlays/ceiling_prop_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `WorldCanvas3DRef` = `preload("res://godot/scripts/geometry/world_canvas3d.gd")`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func setup(visual_offset: Vector2, ceiling_lift: float) -> void:`
- `func set_lights(light_sources: Array) -> void:`

---

### `debris_overlay.gd`

`class_name DebrisOverlay` · extends `Node2D` · 433 lines

`godot/scripts/overlays/debris_overlay.gd`

**Constants / tuning**
- `CircleField3DRef` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `QuadField3DRef` = `preload("res://godot/scripts/geometry/quad_field3d.gd")`

**Public vars**
- `var dust_delay_min: float = 0.25`
- `var dust_delay_max: float = 0.45`
- `var dust_fall_duration_min: float = 0.45`
- `var dust_fall_duration_max: float = 0.75`
- `var dust_settle_duration_min: float = 0.7`
- `var dust_settle_duration_max: float = 1.2`
- `var dust_speck_count_min: int = 7`
- `var dust_speck_count_max: int = 12`
- `var dust_speck_spread: float = 9.0`
- `var dust_speck_radius: float = 2.6`
- `var dust_alpha_gain: float = 1.7`
- `var dust_fade_power: float = 1.3`
- `var glass_dust_count_min: int = 10`
- `var glass_dust_count_max: int = 18`
- `var glass_dust_delay_min: float = 0.04`
- `var glass_dust_delay_max: float = 0.16`
- `var glass_dust_spread_min: float = 0.28`
- `var glass_dust_spread_max: float = 0.46`
- `var glass_dust_settle_min: float = 0.5`
- `var glass_dust_settle_max: float = 0.9`
- `var glass_dust_speck_radius: float = 2.0`
- `var glass_dust_flatten: float = 0.5`
- `var glass_dust_concentration: float = 1.7`
- `var glass_dust_alpha_gain: float = 1.35`
- `var chip_arc_duration_min: float = 0.4`
- `var chip_arc_duration_max: float = 0.6`
- `var chip_settle_duration_min: float = 0.8`
- `var chip_settle_duration_max: float = 1.3`
- `var chip_gravity: float = 420.0`
- `var chip_horizontal_jitter: float = 40.0`
- `var chip_half_w: float = 3.5`
- `var chip_half_h: float = 1.6`
- `var chip_size_jitter_min: float = 0.7`
- `var chip_size_jitter_max: float = 1.3`
- `var chip_rotation_speed_min: float = -10.0`
- `var chip_rotation_speed_max: float = 10.0`
- `var chip_fade_power: float = 1.3`
- `var trickle_count_min: int = 10`
- `var trickle_count_max: int = 22`
- `var trickle_delay_min: float = 0.3`
- `var trickle_delay_max: float = 0.6`
- `var trickle_span_min: float = 0.2`
- `var trickle_span_max: float = 0.6`
- `var trickle_fall_min: float = 0.3`
- `var trickle_fall_max: float = 0.55`
- `var trickle_speed_min: float = 0.65`
- `var trickle_speed_max: float = 1.5`
- `var trickle_darken_min: float = 0.0`
- `var trickle_darken_max: float = 0.4`
- `var trickle_dash_len: Vector2 = Vector2(0.5, 3.0)`
- `var trickle_dash_width: float = 0.3`
- `var trickle_rest_min: float = 0.3`
- `var trickle_rest_max: float = 0.5`
- `var trickle_sway: float = 1.1`
- `var trickle_pile_spread: float = 3.2`
- `var trickle_opacity: float = 0.5`
- `var trickle_origin_shift: Vector2 = Vector2(2.0, -3.0)`
- `var trickle_start_radii: Vector2 = Vector2(3.0, 3.6)`

**Public API**
- `func add_dust(origin: Vector2, target: Vector2, color: Color, anchor_3d: Vector3 = ParticleMathRef.NO_ANCHOR) -> void:`
- `func add_sand_trickle(origin: Vector2, target: Vector2, color: Color) -> void:`
- `func add_glass_dust(center: Vector2, reach: float, color: Color) -> void:`
- `func add_chips(origin: Vector2, target: Vector2, count: int, color: Color, spread_scale: float = 1.0) -> void:`
- `func set_board3d(board: Node3D) -> void:`
- `func clear() -> void:`

---

### `elite_exposure_overlay.gd`

extends `Node2D` · 254 lines

`godot/scripts/overlays/elite_exposure_overlay.gd`

> EliteExposureOverlay — Advanced Tactical Vision for Stealth Mastery Displays sophisticated shadow semantics: - Shadow depth (gradient 0-6) - Exposure confidence (reliability of darkness) - Structural vs temporal shadows - Risk contours and safe corridors - Temporal instability zones NOT visible in normal gameplay. Appears in: - DEV_VISION overlay - Spectator modes - Future elite HUD (equipment unlock) Purpose: Enable high-skill stealth mastery and tactical reading.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var depth_gradient: Dictionary = { 5: Color.RED,              # FULL_LIT (danger) 4: Color.ORANGE,           # DIM 3: Color.YELLOW,           # PENUMBRA 2: Color.GREEN,            # SHADOW 1: Color.CYAN,             # DEEP_SHADOW 0: Color.BLUE,             # OCCLUDED_VOID (extreme stealth) }`
- `var stability_colors: Dictionary = { "static": Color.LIGHT_GREEN,     # Structural: reliable "temporal": Color.YELLOW,        # Flicker: unreliable "dynamic": Color.ORANGE,         # Moving: temporary "occluded": Color.BLUE,          # Structural void: ultimate }`
- `var confidence_gradient_low: Color = Color.RED`
- `var confidence_gradient_high: Color = Color.GREEN`
- `var show_depth: bool = true`
- `var show_confidence: bool = true`
- `var show_stability: bool = false`
- `var show_contours: bool = false`
- `var show_safe_corridors: bool = false`
- `var overlay_opacity: float = 0.4`
- `var exposure_system = null`
- `var tile_size: Vector2 = Vector2(256, 128)`
- `var visual_offset: Vector2 = Vector2.ZERO`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func load_exposure_system(sys) -> void:`
- `func set_board3d(board: Node3D) -> void:`
- `func toggle_mode(mode: String) -> void:`
- `func debug_info() -> String:`

---

### `ember_overlay.gd`

`class_name EmberOverlay` · extends `Node2D` · 426 lines

`godot/scripts/overlays/ember_overlay.gd`

**Constants / tuning**
- `CircleField3DRef` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`

**Public vars**
- `var glow_radius: float = 9.0`
- `var fade_power: float = 1.6`
- `var min_glow_duration: float = 1.5`
- `var max_glow_duration: float = 4.0`
- `var height_bias_low: float = 0.65`
- `var height_bias_high: float = 1.3`
- `var hue_hot_min: float = 0.075`
- `var hue_hot_max: float = 0.145`
- `var hue_cold_min: float = 0.0`
- `var hue_cold_max: float = 0.035`
- `var sat_min: float = 0.75`
- `var sat_max: float = 0.95`
- `var sat_cool_gain: float = 0.18`
- `var val_min: float = 0.60`
- `var val_max: float = 0.85`
- `var val_cool_floor: float = 0.35`
- `var burnt_ember_radius_gain: float = 1.18`
- `var burnt_ember_life_gain: float = 1.08`
- `var burnt_ember_cool_rate: float = 0.85`
- `var hue_cool_ease: float = 0.40`
- `var val_cool_ease: float = 1.80`
- `var radius_jitter_min: float = 0.7`
- `var radius_jitter_max: float = 1.4`
- `var halo_scale_min: float = 1.25`
- `var halo_scale_max: float = 1.8`
- `var halo_alpha_factor: float = 0.20`
- `var pulse_speed_min: float = 2.0`
- `var pulse_speed_max: float = 6.0`
- `var pulse_amount_min: float = 0.15`
- `var pulse_amount_max: float = 0.35`
- `var ember_smoke_color: Color = Color(0.13, 0.11, 0.10, 0.72)`
- `var ember_smoke_scale: float = 0.85`
- `var ember_smoke_radius_gain: float = 0.5`
- `var top_face_lift_gu: float = 0.04`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func set_smoke_overlay(overlay: SmokeSparkOverlay) -> void:`
- `func top_face_anchor(cell: Vector2i, level: int) -> Vector3:`
- `func add_ember(world_pos: Vector2, duration: float = -1.0, velocity: Vector2 = Vector2.ZERO, drag: float = 0.0, rise: float = 0.0, duration_scale: float = 1.0, delay: float = 0.0, radius_scale: float = 1.0, cool_rate: float = 1.0, smoke_on_death: bool = true, floor_pos: Vector2 = ParticleMathRef.NO_FLOOR, anchor_3d: Vector3 = ParticleMathRef.NO_ANCHOR) -> void:`
- `func ember_color_at(e: Dictionary, t: float) -> Color:`
- `func clear() -> void:`

---

### `explosion_flash_overlay.gd`

`class_name ExplosionFlashOverlay` · extends `Node2D` · 340 lines

`godot/scripts/overlays/explosion_flash_overlay.gd`

**Constants / tuning**
- `NEGATIVE_FLASH_SHADER` = `"""`

**Public vars**
- `var strobe_white_alpha: float = 1.0`
- `var strobe_negative_amount: float = 1.0`
- `var strobe_negative_desaturate: float = 1.0`
- `var flash_mode: int = FlashMode.NEGATIVE`

**Public API**
- `func set_negative_z_index(z: int) -> void:`
- `func hold_frame(mode: int) -> void:`
- `func warm() -> void:`
- `func snapshot_now() -> void:`
- `func clear() -> void:`

---

### `exposure_overlay.gd`

extends `Node2D` · 164 lines

`godot/scripts/overlays/exposure_overlay.gd`

> ExposureOverlay — Tactical Visibility Classification Visualization Displays the semantic stealth visibility of each tile as computed by ExposureSystem. This overlay shows tactical exposure, NOT visual brightness. Colors represent stealth risk: - Yellow: FULL_LIT (high risk) - Orange: DIM (moderate risk) - Blue: PENUMBRA (low risk) - Purple: SHADOW (minimal risk) - Dark Blue/Black: DEEP_SHADOW (hidden)

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `EXPOSURE_SYSTEM_CLASS` = `preload("res://godot/scripts/systems/lighting/exposure_system.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var exposure_system`
- `var tile_size: Vector2 = Vector2(256, 128)`
- `var visual_offset: Vector2 = Vector2.ZERO`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `floating_collectible.gd`

`class_name FloatingCollectible` · extends `ObjectMesh3D` · 90 lines

`godot/scripts/overlays/floating_collectible.gd`

> A floating, spinning pickup — the reusable "simplification" display for any object (`ACTOR_MASTER_PLAN` D21/D17/D14) — as a real mesh (RETIRE-2 of R3D-RETIRE-2D; D65). It was a `Sprite2D` cycling 120 baked frame pairs (colour + normal map + two shadow layers, ~48 MB of VRAM per pickup) through a per-pixel relight shader and mirrored into the 3D board by `PropBillboard3D`. Now the model IS in the world: coloured by OUR material registry (D66), lit by the board's cell planes, turning about the vertical by real yaw (so there is no frame count, no frame cache and no per-view re-pick), and its ground shadow is one soft disc that follows the bob. HERITAGE T2 W3 (Director, 2026-11-11: "o item subindo e descendo, flutuando no ar, para evidenciar que é um objeto coletável"): it hovers HOVER_HEIGHT_GU above its cell, bobs BOB_AMPLITUDE_GU over BOB_PERIOD_SEC and spins at ROTATION_DEG_PER_SEC, in WORLD units (the sprite's 60 px and 18 px at the board's 156.8 px a storey). It is a WEAPON row (`weapons/<id>.json` "model") at the size it has in the Agent's hands, lying flat; the map places it (`pickups`). The ground shadow stays pinned to the floor ("deixar claro onde está posicionada a arma em relação ao chão", 2026-07-28): small and sharp (alpha 0.55) at the bottom of the bob, bigger and softer (alpha 0.28) at the top. Rolling on the floor is the grenade's alone; a weapon lying in the scenery is a prop (`"weapon"` in a prop row), not a pickup.

**Constants / tuning**
- `ROTATION_DEG_PER_SEC` = `36.0`
- `BOB_AMPLITUDE_GU` = `0.115`
- `BOB_PERIOD_SEC` = `2.0`
- `HOVER_HEIGHT_GU` = `0.38`
- `LIE_FLAT_DEG` = `Vector3(90.0, 0.0, 0.0)`
- `SHADOW_SCALE_AT_BOTTOM` = `0.45`
- `SHADOW_SCALE_AT_TOP` = `0.6`

**Public vars**
- `var room: Node = null`
- `var gu_cell: Vector2i = Vector2i.ZERO`

**Public API**
- `func setup(p_room: Node, p_gu_cell: Vector2i, weapon_id: String, board: Node3D) -> bool:`

---

### `glass_rain_overlay.gd`

`class_name GlassRainOverlay` · extends `Node2D` · 372 lines

`godot/scripts/overlays/glass_rain_overlay.gd`

**Constants / tuning**
- `ShardField3DRef` = `preload("res://godot/scripts/geometry/shard_field3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `ShardShapes` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `FacadeSamplerClass` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `_S` = `25`
- `_O_FROM` = `0`
- `_O_FROM3` = `2`
- `_O_TO3` = `5`
- `_O_JITTER` = `8`
- `_O_TO` = `10`
- `_O_ARC` = `12`
- `_O_SPIN` = `13`
- `_O_SIZE` = `14`
- `_O_SHAPE` = `15`
- `_O_FLIP` = `16`
- `_O_FLOP` = `17`
- `_O_ROT0` = `18`
- `_O_AVAR` = `19`
- `_O_T0` = `20`
- `_O_FALL` = `21`
- `_O_G` = `22`
- `_O_V0` = `23`
- `_O_GLINT` = `24`
- `_FIELDS` = `["size", "drag", "pop", "t0", "jx", "jy", "arc", "spin", "shape", "flip", "flop", "rot", "avar", "glint"]`

**Public vars**
- `var gravity_gu_s2: float = 9.8`
- `var drag_min: float = 0.55`
- `var pop_max_gu_s: float = 1.2`
- `var fall_frames_floor: int = 6`
- `var stagger_frames: int = 10`
- `var bounce_frames: int = 7`
- `var bounce_scale: float = 0.16`
- `var hold_frames: int = 26`
- `var fade_frames: int = 18`
- `var arc_px_min: float = 6.0`
- `var arc_px_max: float = 22.0`
- `var spin_min: float = -0.22`
- `var spin_max: float = 0.22`
- `var tint: Color = Color(0.80, 0.93, 1.0, 0.62)`
- `var air_alpha: float = 1.35`
- `var air_whiten: float = 0.55`
- `var alpha_var_min: float = 0.70`
- `var pieces_low_bias: float = 1.0`
- `var glint_power: float = 10.0`
- `var glint_strength: float = 0.9`
- `var glint_landed: float = 0.25`
- `var max_shards: int = 3000`
- `var paused: bool = false`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func spawn(flights: Array, pieces_per_voxel_max: int = 4) -> int:`
- `func advance_to(frame: int) -> void:`
- `func live_count() -> int:`
- `func span_frames() -> int:`

---

### `grenade_prop.gd`

`class_name GrenadeProp` · extends `ObjectMesh3D` · 121 lines

`godot/scripts/overlays/grenade_prop.gd`

> The grenade on the ground and in flight, as a real mesh (RETIRE-2 of R3D-RETIRE-2D; `ACTOR` D65). It was a `Sprite2D` showing one of four baked frames (`grenade_frames`, a colour + a normal map per compass direction), relit by a per-pixel shader and mirrored into the 3D board by `PropBillboard3D`. Now it IS a node of the 3D board: the Quaternius `Grenade.glb`, coloured by OUR material registry (D66) and lit by the board's cell planes like every prop, so a perspective change needs no frame swap (the camera turns over one world) and the light and soot come from the world, not from a per-prop light search. What the flight code (`GrenadeController`) still drives is unchanged in meaning: `screen_position` and `flight_px` (`ObjectMesh3D`), the roll (`roll()`, about the axis perpendicular to the travel `set_roll_direction()` was given — a roll across the screen shows the whole turn and one toward the camera shows none, now by geometry instead of by a `roll_dir.x` factor) and `visible`, which the throw code uses as logic (a detonated grenade is hidden). GROUND SHADOW (Director, 2026-08-10: *"durante o vôo da granada, a sombra precisa acompanhar no chão, aumentando e diminuindo a opacidade e a difusão, de acordo com a distância vertical. Quando a granada encosta no chão a sombra é muito bem definida e bem menor, por baixo do asset."*). One height drives size, strength and softness, so they cannot disagree about how high the grenade is. `SHADOW_HEIGHT_REF_PX` is where the flight look is fully reached: `ThrowArcOverlay.arc_height_for()` floors every apex at `launch_px * 1.4`, 89.6 px for a standing throw, so even the shortest throw reaches the full effect at its apex and longer ones hold it. The strengths are `FloatingCollectible`'s ratified ground alpha (0.55) and the flight alpha MEASURED on the old shadow (0.35: the softer one read too faint under a body that flies past 90 px).

**Constants / tuning**
- `BOMB_ID` = `"frag_grenade"`
- `SHADOW_HALF_OF_HEIGHT` = `0.7`
- `CONTRAST` = `1.8`
- `SHADOW_HEIGHT_REF_PX` = `90.0`
- `SHADOW_STRENGTH_AT_GROUND` = `0.55`
- `SHADOW_STRENGTH_IN_FLIGHT` = `0.35`
- `SHADOW_SCALE_AT_GROUND` = `0.80`
- `SHADOW_SCALE_IN_FLIGHT` = `1.05`
- `SHADOW_SOFTNESS_IN_FLIGHT` = `0.7`
- `FUSE_LOCAL_FRACTION` = `Vector3(0.0, 1.0, 0.0)`

**Public vars**
- `var room: Node = null`
- `var gu_cell: Vector2i = Vector2i.ZERO`
- `var base_cell: Vector2i = Vector2i.ZERO`

**Public API**
- `func setup(p_room: Node, p_gu_cell: Vector2i, p_base_cell: Vector2i, board: Node3D) -> bool:`
- `func fuse_point_world() -> Vector3:`
- `func set_roll_direction(screen_dir: Vector2) -> void:`
- `func roll(angle: float) -> void:`
- `func set_flight_height_px(px: float) -> void:`
- `func update_cell(p_gu_cell: Vector2i) -> void:`

---

### `gu_grid_overlay.gd`

`class_name GuGridOverlay` · extends `Node2D` · 85 lines

`godot/scripts/overlays/gu_grid_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `COLOR_BLACK` = `Color(0.0, 0.0, 0.0, 0.35)`
- `LINE_WIDTH` = `1.5`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public API**
- `func setup(visual_grid_offset: Vector2) -> void:`
- `func set_room_size(room_size: Vector2i) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `height_overlay.gd`

extends `Node2D` · 282 lines

`godot/scripts/overlays/height_overlay.gd`

> HeightOverlay — DEV visualization of height classes and structural semantics Displays: - Height classes (FLOOR, LOW_COVER, HUMAN, TALL, OVERHEAD) - Structural categories - Occluders and light blockers - Light anchor sockets - Subfloor hazards Color coding makes semantic information immediately readable. Shows the "worldbuilding reality" independent of sprite appearance.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TileSemanticsClass` = `preload("res://godot/scripts/world/tile_semantics.gd")`
- `LightAnchorClass` = `preload("res://godot/scripts/systems/lighting/light_anchor.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var tile_semantics_map: Dictionary = {}`
- `var light_anchors: Array = []`
- `var tile_size: Vector2 = Vector2(256, 128)`
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var height_colors := { 0: Color(0.8, 0.7, 0.6, 0.6),           # Tan (FLOOR) 1: Color(0.6, 0.8, 0.6, 0.6),           # Light green (LOW_COVER) 2: Color(0.7, 0.7, 1.0, 0.6),           # Light blue (HUMAN) 3: Color(0.9, 0.6, 0.6, 0.6),           # Light red (TALL) 4: Color(0.8, 0.6, 0.9, 0.6),           # Light purple (OVERHEAD) }`
- `var struct_colors := { TileSemanticsClass.STRUCT_FLOOR: Color(0.9, 0.8, 0.7, 0.5), TileSemanticsClass.STRUCT_LOW_COVER: Color(0.5, 0.9, 0.5, 0.5), TileSemanticsClass.STRUCT_WALL: Color(0.8, 0.4, 0.4, 0.5), TileSemanticsClass.STRUCT_TALL: Color(0.9, 0.5, 0.4, 0.5), TileSemanticsClass.STRUCT_OVERHEAD: Color(0.7, 0.6, 0.9, 0.5), }`
- `var show_height: bool = true`
- `var show_structural: bool = false`
- `var show_blockers: bool = true`
- `var show_anchors: bool = true`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func toggle_mode(mode: String) -> void:`
- `func load_semantics(semantics_map: Dictionary) -> void:`
- `func load_anchors(anchors: Array) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `layout_overlay3d.gd`

extends `Node3D` · 147 lines

`godot/scripts/overlays/layout_overlay3d.gd`

> LayoutOverlay3D — the map's anchors drawn ON the board (CAPTURE_RAILS_MASTER_PLAN §9, CR-4): bounds, buffer ring, envelope reserve, compass corners and side names, the agent's start, the exits, every POI (a pin + its id) and region (a wire box + its id), and one rail's path. A dev overlay (English labels), world space and depth-tested like every new VFX (RENDER3D rule: world-space state, never screen pixels). Built when switched on, freed when switched off: zero cost otherwise. The future editor's viewport layer.

**Constants / tuning**
- `MapLayoutRef` = `preload("res://godot/scripts/world/maps/map_layout.gd")`
- `MapCompassRef` = `preload("res://godot/scripts/world/maps/map_compass.gd")`
- `MapEnvelopeRef` = `preload("res://godot/scripts/world/maps/map_envelope.gd")`
- `COL_BOUNDS` = `Color(1.0, 1.0, 1.0, 0.9)`
- `COL_RING` = `Color(0.6, 0.6, 0.6, 0.6)`
- `COL_RESERVE` = `Color(1.0, 0.75, 0.2, 0.8)`
- `COL_REGION` = `Color(0.3, 0.9, 1.0, 0.95)`
- `COL_POI` = `Color(1.0, 0.3, 0.8, 1.0)`
- `COL_AGENT` = `Color(0.3, 1.0, 0.4, 1.0)`
- `COL_EXIT` = `Color(0.7, 0.4, 1.0, 1.0)`
- `COL_RAIL` = `Color(1.0, 1.0, 0.2, 1.0)`
- `LIFT` = `0.02`

**Public API**
- `func build(ml: RefCounted, rail_id: String = "") -> void:`

---

### `light_overlay.gd`

extends `Node2D` · 140 lines

`godot/scripts/overlays/light_overlay.gd`

> LightOverlay — Visual debug overlay for light sources Shows: - Light position and radius - Light type and height class - Direction vectors (for cone/directional types) - Active/inactive state Only visible in DEV_VISION mode.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**@export**
- `light_registry = null`
- `tile_size: Vector2 = Vector2(128, 64)`
- `visual_offset: Vector2 = Vector2(0, 0)`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `light_ray_overlay.gd`

extends `Node2D` · 114 lines

`godot/scripts/overlays/light_ray_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `WorldCanvas3DRef` = `preload("res://godot/scripts/geometry/world_canvas3d.gd")`

**@export**
- `visual_offset: Vector2 = Vector2.ZERO`

**Public vars**
- `var ray_color: Color       = Color(1.0, 0.82, 0.30, 1.0)`
- `var alpha_full_lit: float  = 1.0`
- `var alpha_dim: float       = 1.0`
- `var ceiling_lift: float    = 0.0`

**Public API**
- `func setup(v_offset: Vector2, lift: float) -> void:`
- `func set_board3d(board: Node3D) -> void:`
- `func refresh(shadow_results: Array) -> void:`

---

### `noise_overlay.gd`

extends `Node2D` · 84 lines

`godot/scripts/overlays/noise_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public API**
- `func setup( room_ref: Node2D, visual_offset: Vector2, noise_system ) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `occlusion_overlay.gd`

extends `Node2D` · 172 lines

`godot/scripts/overlays/occlusion_overlay.gd`

> Occlusion Overlay — DEV visualization of occluded geometry Displays: voxel cells that occlude the agent, color-coded by ring distance. This is the only visual output of OCC-01 (geometry computation).

**Constants / tuning**
- `OcclusionSetClass` = `preload("res://godot/scripts/systems/occlusion_set.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var occlusion_set: OcclusionSetClass = null`
- `var voxel_board = null`
- `var voxel_tile_size: Vector2 = Vector2(32, 16)`
- `var ring_colors := { 0: Color(1.0, 0.0, 0.0, 0.5),   # Red — ring 0 (nearest, most transparent) 1: Color(1.0, 0.5, 0.0, 0.5),   # Orange — ring 1 (middle) 2: Color(1.0, 1.0, 0.0, 0.5),   # Yellow — ring 2 (outer, least transparent) }`

**Public API**
- `func set_occlusion_set(occ_set: OcclusionSetClass) -> void:`
- `func set_voxel_board(renderer) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `shadow_boundary_overlay.gd`

extends `Node2D` · 148 lines

`godot/scripts/overlays/shadow_boundary_overlay.gd`

> ShadowBoundaryOverlay — Always-visible shadow region visualization Renders two passes on shadow cells: 1. Semi-transparent fill (vignette effect) inside shadow tiles 2. Dark lines on boundaries where shadow meets non-shadow Uses pure drawing (no blend mode) so lines are not overridden by multiply blend. Updated whenever lighting rebuilds via set_shadow_cells().

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**@export**
- `visual_offset: Vector2 = Vector2(0, 0)`

**Public API**
- `func setup(offset: Vector2) -> void:`
- `func set_full_shadow_cells(cells: Array[Vector2i]) -> void:`
- `func set_lite_shadow_cells(cells: Array[Vector2i]) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `shadow_overlay.gd`

extends `Node2D` · 115 lines

`godot/scripts/overlays/shadow_overlay.gd`

> ShadowOverlay — Debug visualization of shadow projection Shows computed shadow topology from ShadowProjector. Only visible in DEV_VISION mode. Display includes: - Directly lit tiles (bright green) - Penumbra/dim zone (yellow) - Shadow tiles (dark blue) - Deep shadow tiles (very dark) - Occlusion boundaries (red outline)

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**@export**
- `shadow_projector = null`
- `light_registry = null`
- `visual_offset: Vector2 = Vector2(0, 0)`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `shrapnel_overlay.gd`

`class_name ShrapnelOverlay` · extends `Node2D` · 222 lines

`godot/scripts/overlays/shrapnel_overlay.gd`

**Constants / tuning**
- `CircleField3DRef` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `QuadField3DRef` = `preload("res://godot/scripts/geometry/quad_field3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`

**Public vars**
- `var glow_radius: float = 16.0`
- `var min_lifetime: float = 0.45`
- `var max_lifetime: float = 0.85`
- `var max_velocity: float = 1600.0`
- `var frag_count: int = 12`
- `var frag_color: Color = Color(0.05, 0.05, 0.06, 1.0)`
- `var trail_length: float = 46.0`
- `var trail_segments: int = 4`
- `var trail_head_alpha: float = 0.34`
- `var trail_tail_alpha: float = 0.0`
- `var trail_width: float = 5.0`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func spawn_shrapnel(blast_center: Vector2, plan: Dictionary, voxel_board, floor_pos: Vector2 = ParticleMathRef.NO_FLOOR) -> void:`
- `func clear() -> void:`

---

### `smoke_spark_overlay.gd`

`class_name SmokeSparkOverlay` · extends `Node2D` · 387 lines

`godot/scripts/overlays/smoke_spark_overlay.gd`

**Constants / tuning**
- `CircleField3DRef` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `QuadField3DRef` = `preload("res://godot/scripts/geometry/quad_field3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`

**Public vars**
- `var smoke_blob_count_min: int = 2`
- `var smoke_blob_count_max: int = 3`
- `var smoke_duration_min: float = 1.8`
- `var smoke_duration_max: float = 3.2`
- `var smoke_start_radius: float = 6.0`
- `var smoke_end_radius: float = 16.0`
- `var smoke_3d_radius_scale: float = 0.8`
- `var smoke_drift_x: float = 10.0`
- `var smoke_drift_y_min: float = 48.0`
- `var smoke_drift_y_max: float = 82.0`
- `var smoke_drift_damping: float = 0.78`
- `var smoke_fade_power: float = 1.4`
- `var smoke_spawn_jitter: float = 4.0`
- `var spark_speed_min: float = 90.0`
- `var spark_speed_max: float = 220.0`
- `var spark_gravity: float = 0.0`
- `var spark_duration_min: float = 0.45`
- `var spark_duration_max: float = 0.85`
- `var spark_trail_length: float = 15.0`
- `var spark_trail_segments: int = 4`
- `var spark_trail_tail_alpha: float = 0.12`
- `var spark_width: float = 1.9`
- `var spark_fade_power: float = 1.2`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func add_smoke(pos: Vector2, color: Color, scale: float = 1.0, duration_scale: float = 1.0, blob_count_override: int = 0, drift_scale: float = 1.0, delay: float = 0.0, floor_pos: Vector2 = ParticleMathRef.NO_FLOOR, anchor_3d: Vector3 = ParticleMathRef.NO_ANCHOR, style: Dictionary = {}) -> void:`
- `func add_sparks(pos: Vector2, count: int, color: Color, speed_scale: float = 1.0, duration_scale: float = 1.0, floor_pos: Vector2 = ParticleMathRef.NO_FLOOR, anchor_3d: Vector3 = ParticleMathRef.NO_ANCHOR, cone_dir: Vector2 = Vector2.ZERO, cone_half_angle: float = 0.0) -> void:`
- `func smoke_count() -> int:`
- `func clear() -> void:`

---

### `target_cursor_overlay.gd`

`class_name TargetCursorOverlay` · extends `Node3D` · 66 lines

`godot/scripts/overlays/target_cursor_overlay.gd`

**Constants / tuning**
- `SHADER_PATH` = `"res://godot/shaders/virtual_object3d.gdshader"`

**Public vars**
- `var mark_color: Color = Color(1.0, 0.0, 0.0, 1.0)`
- `var overlay_strength: float = 0.5`
- `var hatch_px: float = 2.0`
- `var hatch_spacing_px: float = 8.0`

**Public API**
- `func set_board3d(board: Node3D) -> void:`
- `func show_at(center: Vector2) -> void:`
- `func clear() -> void:`

---

### `temporal_overlay.gd`

extends `Node2D` · 282 lines

`godot/scripts/overlays/temporal_overlay.gd`

> TemporalOverlay — DEV Visualization of Temporal Lighting Effects Displays: - Light positions and temporal states (ON/OFF/FLICKER/PULSE) - Energy levels and multipliers - Rotation directions for spotlights - Frequency information (flicker intervals, pulse speeds) Updated every frame to show real-time temporal animation. Purpose: Validate stealth temporal behavior, debug timing, ensure auditability.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_CENTER_OFFSET` = `Vector2(0.0, 64.0)`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var state_colors: Dictionary = { "on": Color.WHITE,           # Fully on "off": Color(0.2, 0.2, 0.2), # Off/dark "flicker": Color.YELLOW,     # Flickering "pulse": Color.CYAN,         # Pulsing }`
- `var show_lights: bool = true`
- `var show_state_labels: bool = true`
- `var show_energy_bars: bool = true`
- `var show_rotations: bool = true`
- `var ui_scale: float = 1.5`
- `var light_registry = null`
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var fixture_lift: float = 0.0`
- `var all_lights: Array = []`
- `var flicker_animation_phase: float = 0.0`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func load_lights(registry) -> void:`
- `func set_board3d(board: Node3D) -> void:`
- `func debug_info() -> String:`

---

### `throw_arc_overlay.gd`

`class_name ThrowArcOverlay` · extends `Node2D` · 268 lines

`godot/scripts/overlays/throw_arc_overlay.gd`

**Constants / tuning**
- `WorldCanvas3DRef` = `preload("res://godot/scripts/geometry/world_canvas3d.gd")`
- `DASH` = `2`

**Public vars**
- `var arc_color: Color = Color(1.0, 0.8, 0.3, 0.7)`
- `var line_width: float = 2.0`
- `var arc_segments: int = 24`
- `var arc_height_ratio: float = 0.35`
- `var bounce_height_ratio: float = 0.12`
- `var bounce_duration_s: float = 0.18`
- `var flight_turns: float = 1.0`
- `var roll_turns_at_max_range: float = 1.0 / 8.0`
- `var roll_back_ratio: float = 0.5`
- `var roll_back_duration_ratio: float = 0.7`
- `var roll_radius_px: float = 11.0`

**Public API**
- `func settle_duration_at_max_range(cook_s: float) -> float:`
- `func set_board3d(board: Node3D) -> void:`
- `func launch_elevation(from_pos: Vector2, to_pos: Vector2, launch_px: float) -> float:`
- `func show_arc(from_pos: Vector2, to_pos: Vector2) -> void:`
- `func show_roll(at: PackedVector2Array, floor_under: PackedVector2Array, down: int) -> void:`
- `func set_launch_height(launch_px: float) -> void:`
- `func clear() -> void:`

---

### `throw_perimeter_overlay.gd`

`class_name ThrowPerimeterOverlay` · extends `Node2D` · 83 lines

`godot/scripts/overlays/throw_perimeter_overlay.gd`

**Constants / tuning**
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var perimeter_color: Color = Color(1.0, 0.3, 0.3, 1.0)`
- `var line_alpha: float = 0.75`
- `var line_width: float = 2.0`
- `var arc_segments: int = 64`

**Public API**
- `func show_perimeter(center: Vector2, radius_gu: float) -> void:`
- `func set_board3d(board: Node3D) -> void:`
- `func clear() -> void:`

---

### `tile_overlay.gd`

extends `Node2D` · 220 lines

`godot/scripts/overlays/tile_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_HALF_W` = `128.0`
- `TILE_HALF_H` = `64.0`
- `PRIO_SHADOW` = `1`
- `PRIO_NAV` = `4`
- `PRIO_DEV` = `5`
- `PALETTE` = `{ ## Shadows — cool-blue tint, intensity encoded as the RGB multiply factor. ## Each step keeps a different fraction of floor brightness → smooth gradient, ## floor texture reads through at every level. "shadow_full":   Color(0.48, 0.48, 0.58, 1.0),  ## darkest — keeps ~48% brightness "shadow_mid":    Color(0.60, 0.60, 0.68, 1.0),  ## keeps ~60% "shadow_lite":   Color(0.70, 0.70, 0.78, 1.0),  ## penumbra — keeps ~70% "lit":           Color(1.00, 1.00, 1.00, 0.00),  ## no overlay (skipped: alpha≈0) ## Artistic shadow spill — soft cosmetic halo around full-shadow tiles. Its colors ## are computed PER-CELL in room._spill_color (directional + density-driven), not from ## fixed keys here, and painted via set_cells_colored(). PURELY VISUAL: detection reads ## the exposure grid, never this overlay — the spill grants no hiding value. ## Detection cone — 5 probability bands "detect_0":      Color(0.30, 1.00, 0.30, 0.70),  ## 0.0–0.2   light green "detect_1":      Color(0.60, 0.95, 0.50, 0.75),  ## 0.2–0.4 "detect_2":      Color(1.00, 0.95, 0.30, 0.75),  ## 0.4–0.6   yellow "detect_3":      Color(1.00, 0.60, 0.30, 0.75),  ## 0.6–0.8   orange "detect_4":      Color(1.00, 0.20, 0.20, 0.80),  ## 0.8–1.0   red ## Exits and markers "exit":          Color(0.55, 0.10, 0.90, 0.28),  ## pure purple — segment exits "spawn":         Color(0.20, 0.20, 0.20, 0.40),  ## dark gray — spawn position "spawn_dev":     Color(0.20, 0.20, 0.20, 0.40),  ## dark gray — spawn in DEV_VISION ## Objectives "objective":     Color(0.90, 0.75, 0.20, 0.75),  ## gold/amber — primary objective "secondary":     Color(0.75, 0.75, 0.75, 0.60),  ## light gray — secondary }`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public API**
- `func setup(visual_offset: Vector2 = Vector2.ZERO) -> void:`
- `func paint(cell: Vector2i, color: Color, priority: int = 0) -> void:`
- `func paint_named(cell: Vector2i, palette_key: String, priority: int = 0) -> void:`
- `func clear_priority(priority: int) -> void:`
- `func clear_all() -> void:`
- `func set_cells(cells: Array[Vector2i], color: Color, priority: int = 0) -> void:`
- `func set_cells_named(cells: Array[Vector2i], palette_key: String, priority: int = 0) -> void:`
- `func set_cells_colored(colored: Dictionary, priority: int = 0) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `tile_risk_overlay.gd`

extends `Node2D` · 135 lines

`godot/scripts/overlays/tile_risk_overlay.gd`

> TileRiskOverlay — Tactical Threat Heatmap Visualization Displays per-tile risk/threat assessment based on tactical exposure. Shows detection probability heatmap (red = danger, blue = safe). Color gradient: Blue (safe) → Green → Yellow → Orange → Red (danger)

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var exposure_system`
- `var tile_size: Vector2 = Vector2(256, 128)`
- `var visual_offset: Vector2 = Vector2.ZERO`

**Public API**
- `func set_dev_vision(enabled: bool) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `tracer_overlay.gd`

`class_name TracerOverlay` · extends `Node2D` · 180 lines

`godot/scripts/overlays/tracer_overlay.gd`

**Constants / tuning**
- `CORE_COLOR` = `Color(1.0, 0.93, 0.72, 0.95)`
- `TAIL_COLOR` = `Color(1.0, 0.62, 0.22, 0.55)`
- `CORE_WIDTH_PX` = `2.0`
- `TAIL_WIDTH_PX` = `4.0`
- `HOLD_FRAMES` = `5`
- `FADE_FRAMES` = `3`
- `STREAK_FRACTION` = `0.16`
- `HEAD_RADIUS_PX` = `2.6`
- `HEAD_COLOR` = `Color(1.0, 0.97, 0.86, 1.0)`
- `BOLT_FRACTION` = `0.3`
- `BOLT_TAIL_WIDTH_PX` = `6.0`
- `BOLT_CORE_WIDTH_PX` = `2.5`
- `BOLT_HEAD_RADIUS_PX` = `3.6`
- `BOLT_FLASH_RADIUS_PX` = `9.0`
- `WorldCanvas3DRef` = `preload("res://godot/scripts/geometry/world_canvas3d.gd")`

**Public API**
- `func add_tracer(from: Vector2, to: Vector2, from_floor: Vector2 = Vector2.INF, to_floor: Vector2 = Vector2.INF, energy: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `trail_overlay.gd`

extends `Node2D` · 68 lines

`godot/scripts/overlays/trail_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public API**
- `func setup(room_ref: Node2D, visual_offset: Vector2) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `vent_emitter.gd`

`class_name VentEmitter` · extends `Node` · 83 lines

`godot/scripts/overlays/vent_emitter.gd`

> VentEmitter — a steady plume rising from a floor vent (R3D-SURFACES SM-6, 2026-10-06; DS-14: "um vapor subindo pela grade por enquanto"). The map's `ground_vents` section places vents (a grating over a vent shaft, a roof outlet) and this node makes each one breathe: every `interval` seconds a vent releases a small puff through `emit`, which the `Room` turns into `SmokeSparkOverlay.add_smoke()` (the existing world-space, depth-tested smoke, one draw call). COSMETIC like every floor mark: nothing is saved and nothing is gameplay. Each vent has its own phase (a hash of its position, never a RNG), so a row of vents does not pulse in step and every run looks the same (B4). The timing is pure (`step()` returns what to emit and touches nothing else), so the selftest pins it without a renderer.

**Public API**
- `func setup(instances: Array, emit: Callable) -> void:`
- `func count() -> int:`
- `func clear() -> void:`
- `func step(delta: float) -> Array:`

---

## systems/

### `board_probe.gd`

`class_name BoardProbe` · extends `RefCounted` · 288 lines

`godot/scripts/systems/board_probe.gd`

> BoardProbe — the world's voxel state, written as data another run can be compared against value by value. RENDER3D R3D-0 (`RENDER3D_MASTER_PLAN` §4). Every later stage of that plan moves voxel state, or its drawing, from one owner to another: objects to a packed store, tile-shaped plan entries to render-neutral ones, the 2D board to the 3D one. Each move is judged the same way — the world after it must be the world before it — and this is the instrument that says so. WHY NOT THE CELL PROBE. `INFILTRAITOR_CELL_PROBE` answers "did a voxel come back" by reading the TileMapLayer, which is exactly what R3D-END deletes: a gate built on it would die with the thing it judges. This reads the voxel containers and the cell planes — the simulation's own record — and never a tile. A DUMP, one record per line, text so a comparison can name what moved: BOARDPROBE <version> <label> META <key> <value>                    informational, never counted as a difference M <index> <material id>               written before the first container using it C <kind> <id> <n> <coords> <state>    kind = slice | column | slab P <level> <w> <h> <format> <ox> <oy> <plane> END voxels=<n> containers=<n> materials=<n> levels=<n> - `coords`: base64 of little-endian int32 triples (grid x, grid y, level), one per voxel, in the container's own order. - `state`: base64 of 4 bytes per voxel — 0  visible (bit 0) · damage_state (bits 1-2) · damage_is_blast (bit 3) · damage_carved_side (bits 4-6) 1  damage_variant   2  damage_substrate   3  material index (the `M` lines) - An empty container writes `-` for both. - `plane`: base64 of the GZIP-compressed `Image.get_data()` of one level's cell plane (RG8 today: R = face soot code, G = light bucket). The cell at texel (tx, ty) is (tx − ox, ty − oy). VALUES, NOT HASHES. The plan names hashes grouped by container and level. A hash can say THAT two runs differ, never WHERE, and the whole PLAYGROUND board is a few MB of text — so the dump carries the values and the comparison does the grouping. `dirty` is deliberately absent: it is TIC bookkeeping, cleared within the frame. `face_atlas_rect` retires with the atlas. Everything else a `Voxel` holds is in. THE COMPARISON LIVES IN ONE PLACE: `tools/persistent/board_probe.py diff`. This file only writes. ⚠️ LOUD ON A VALUE THE FORMAT CANNOT HOLD. A `PackedByteArray` element silently wraps anything outside 0..255, so a variant of 256 would read back as 0 and match a voxel it does not match. Every packed field is range-checked, and one bad value aborts the write and removes the partial file.

**Constants / tuning**
- `FORMAT_VERSION` = `1`
- `KIND_SLICE` = `"slice"`
- `KIND_COLUMN` = `"column"`
- `KIND_SLAB` = `"slab"`
- `KIND_PROP` = `"prop"`

---

### `capture_framer.gd`

extends `RefCounted` · 74 lines

`godot/scripts/systems/capture/capture_framer.gd`

> CaptureFramer — framing that is COMPUTED, never typed (CAPTURE_RAILS_MASTER_PLAN §6.3). Pure: no nodes, no state. The board's camera (`Board3DLive._make_camera()` / `_process()`): orthographic, KEEP_HEIGHT, pitch -30°, yaw 45° + the view's yaw, looking at a GROUND point (y = 0) with `size = canvas_height / zoom / px_per_unit`. So a set of world points fits when their extents along the camera's right and up axes fit `size × aspect` by `size`; the centre of those extents is the screen centre, and the ground point that projects there is a 2 × 2 solve (always solvable: the pitch is not zero). Depth never matters (orthographic). Input boxes are WORLD AABBs (`MapLayout.to_world_box()`); output `ground_centre` is the world (x, z) the camera must look at.

**Constants / tuning**
- `PITCH_DEG` = `-30.0`
- `BASE_YAW_DEG` = `45.0`
- `VIEW_YAW` = `{"N": 0.0, "E": 90.0, "S": 180.0, "W": 270.0}`
- `MARGIN` = `{"wide": 0.10, "detail": 0.05, "fit": 0.08, "close": 0.10}`
- `ZOOM_MIN` = `0.08`
- `ZOOM_MAX` = `4.0`
- `DETAIL_MIN_BOX` = `Vector3(3.0, 1.0, 3.0)`

---

### `capture_profiles.gd`

extends `RefCounted` · 37 lines

`godot/scripts/systems/capture/capture_profiles.gd`

> CaptureProfiles — the capture profiles of `capture/profiles.json` (CAPTURE_RAILS_MASTER_PLAN §5), the one file the game and `tools/persistent/capture.py` both read. A profile says the machine, whether the HUD shows (R5), the turn default of a rail (R9) and, per SHAPE (portrait / landscape), the framing and the window.

**Constants / tuning**
- `PATH` = `"res://capture/profiles.json"`

---

### `cell_plane_store.gd`

`class_name CellPlaneStore` · extends `RefCounted` · 297 lines

`godot/scripts/systems/cell_plane_store.gd`

> CellPlaneStore — the render-neutral home for the per-cell soot/light planes. RENDER3D R3D-2 step 3. Moved out of `VoxelBoard` verbatim (a relocation, not a redesign — the API already matched what a future reader needs): one 512x512 `Image.FORMAT_RG8` per level, R = the per-face soot code (0..215 base 6, 172 = clean; PERF-P2, widened for the charred tone 2026-09-29), G = the light bucket (0..11, PERF-P3; 255 = `BUCKET_UNWRITTEN`, never written). `VoxelBoard` is now one reader/writer of this store, same standing the 3D board will have — `cell_plane_image()`/`cell_plane_levels()` are already documented as "read-only by contract" for exactly that use (DIAG-21). See `RENDER3D_MASTER_PLAN` R3D-2: "the cell planes move to a render-neutral owner (name decided at build time), which both renderers read."

**Constants / tuning**
- `BUCKET_UNWRITTEN` = `255`
- `PLANE_MARGIN` = `16`

**Public API**
- `func write_soot(level: int, cell: Vector2i, code: int) -> void:`
- `func write_bucket(level: int, cell: Vector2i, bucket: int) -> int:`
- `func write_warm(level: int, cell: Vector2i, warm: int) -> bool:`
- `func write_buckets_level(level: int, cells: Array, buckets: PackedByteArray) -> void:`
- `func write_buckets_levels(levels: Array, cells: Array, buckets: Array) -> void:`
- `func bucket_at(level: int, cell: Vector2i) -> int:`
- `func soot_at(level: int, cell: Vector2i) -> int:`
- `func plane_image(level: int) -> Image:`
- `func plane_levels() -> Array:`
- `func flush(_skip_writes: bool) -> int:`
- `func ensure_level(level: int) -> void:`
- `func reset_all() -> void:`

---

### `cosmetic_density.gd`

`class_name CosmeticDensity` · 43 lines

`godot/scripts/systems/cosmetic_density.gd`

> CosmeticDensity — how many purely decorative particles a device is asked to draw. Roadmap step A1 (2026-10-07): the shard rain, the ember burst, the smoke blobs and the debris pieces scale per device; GAMEPLAY NEVER DOES. Only sites that draw and own no state may ask `scaled()` — a count that feeds the plan, the store, a damage roll or a persisted record must not. `DevFlags` sets `factor` at boot from `COSMETIC_DENSITY` (`low` / `mid` / `high`, or a float in (0, 1]). The default is 1.0, which returns every count unchanged, so the desktop and every gate are bit-identical to before this class existed.

**Constants / tuning**
- `TIER_LOW` = `0.4`
- `TIER_MID` = `0.7`
- `TIER_HIGH` = `1.0`
- `FLOOR_FACTOR` = `0.1`

---

### `attachment_def.gd`

`class_name AttachmentDef` · 76 lines

`godot/scripts/systems/destruction/attachment_def.gd`

> AttachmentDef — an item mounted ON a weapon (`attachments/<id>.json`). MOVEMENT §11.6 step 2, Director 2026-11-17: the suppressor is an accessory of its own ("acessório montável"), fitted only to the bullet pistols of the H1 family. `kind` names where it goes ("muzzle": on the barrel's end); `fits` the weapon rows that take it; `gameplay` what it changes (GAMEPLAY-01 sets the numbers; the noise pipeline is unbuilt). Its model is placed by `mount`: the model's frame in the REFERENCE weapon's frame (`mount.on`, the H1 pistol) taken at that weapon's muzzle, read off the Director's lab file (`family_lab.py readback`); on another weapon of the family it sits on THAT weapon's muzzle, in that weapon's units (`mount_on`). `muzzle` is where a round now leaves: a point of the attachment's own model.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`

**Public vars**
- `var id: String = ""`
- `var kind: String = ""`
- `var fits: PackedStringArray = []`
- `var gameplay: Dictionary = {}`
- `var model_path: String = ""`
- `var surface_materials: Dictionary = {}`
- `var mount_on: String = ""`
- `var mount: Transform3D = Transform3D.IDENTITY`
- `var muzzle: Vector3 = Vector3.INF`
- `var girth: float = 1.0`

**Public API**
- `func mount_in(w: WeaponDef, w_scale: float) -> Transform3D:`

---

### `attachment_registry.gd`

`class_name AttachmentRegistry` · 53 lines

`godot/scripts/systems/destruction/attachment_registry.gd`

> AttachmentRegistry — what mounts on a weapon (`attachments/*.json`, two tiers like `WeaponRegistry`: user:// wins on an id).

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `RES_DIR` = `"res://attachments"`
- `USER_DIR` = `"user://attachments"`

**Public vars**
- `var registry: Dictionary = {}`
- `var load_errors: Array[String] = []`

**Public API**
- `func get_attachment(p_id: String) -> AttachmentDef:`
- `func fitting(weapon_id: String, kind: String = "muzzle") -> PackedStringArray:`

---

### `blast_calculator.gd`

`class_name BlastCalculator` · 1909 lines

`godot/scripts/systems/destruction/blast_calculator.gd`

> BlastCalculator — DESTRUCTION_MASTER_PLAN Part 3 ("the trigger"). Pure/static: everything it needs is passed in (no registry ownership, same statelessness as EarthVariantSelector) so it stays testable in isolation against synthetic fixtures, matching every other Part's selftest convention. Three-stage pipeline for one detonation: 1. flood_gu_rings() — wall-aware BFS from the source GU, one ring per GU step, capped at the bomb's range. Director (this session): walls block/reduce propagation — reuses the same blocked-edge gate movement_overlay.gd already uses for movement, not a naive radius. 2. find_affected_containers() — every wall Slice and roof Slab (Role. CEILING) touching a flooded GU, ring-tagged. The GU flood step IS the "walk sideways along the wall" step (a wall's own footprint GU sits in the flood like any other GU), so no separate wall-run adjacency walk is needed here. 3. apply_container_damage() — combines a container's ring multiplier with MaterialResistanceTable to get a destroy/crack voxel COUNT, then picks WHICH voxels deterministically (FNV-1a hash-and-rank, mirroring EarthVariantSelector — no RNG, same inputs always produce the same result).

**Constants / tuning**
- `GRENADE_LEVEL` = `0`
- `VoxelWeaknessRef` = `preload("res://godot/scripts/systems/destruction/voxel_weakness.gd")`
- `NO_EPICENTER_BIAS` = `Vector2i(-999999, -999999)`
- `FACE_SOOT_CLEAN` = `4`
- `FACE_SOOT_CHAR` = `5`
- `_SOOT_NEIGHBOURS` = `[Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]`
- `SOOT_EDGE_DIAGONALS` = `[ Vector3i(1, 1, 0), Vector3i(1, -1, 0), Vector3i(-1, 1, 0), Vector3i(-1, -1, 0), Vector3i(1, 0, 1), Vector3i(1, 0, -1), Vector3i(-1, 0, 1), Vector3i(-1, 0, -1), Vector3i(0, 1, 1), Vector3i(0, 1, -1), Vector3i(0, -1, 1), Vector3i(0, -1, -1)]`

---

### `bomb_def.gd`

`class_name BombDef` · 125 lines

`godot/scripts/systems/destruction/bomb_def.gd`

> BombDef — bomb/grenade definition resource. DESTRUCTION_MASTER_PLAN Part 3 ("the trigger"). Mirrors PropDef's shape exactly (plain object + from_json() factory, not a Godot Resource) so multiple bomb types can be authored as data instead of hardcoded per detonation — "outras bombas terão um alcance maior ou menor, de acordo com o tipo, tamanho e habilidades de cada personagem" (Director, this session).

**Public vars**
- `var id: String`
- `var ring_multipliers: Array[float] = []`
- `var destroy_ring_weights: Array[float] = []`
- `var dent_ring_weights: Array[float] = []`
- `var crack_ring_weights: Array[float] = []`
- `var soot_ring_tones: Array[int] = []`
- `var smoke_ring_weights: Array[float] = []`
- `var gameplay: Dictionary = {}`
- `var tags: Array[String] = []`
- `var model_path: String = ""`
- `var surface_materials: Dictionary = {}`
- `var height_gu: float = 0.0`
- `var size_certified: String = ""`

---

### `bomb_registry.gd`

`class_name BombRegistry` · 88 lines

`godot/scripts/systems/destruction/bomb_registry.gd`

> BombRegistry — Bomb definitions catalog (two-tier: res:// + user://). Line-for-line the PropRegistry pattern (godot/scripts/systems/prop_registry.gd): user-tier bombs override res:// bombs on id collision.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `RES_BOMBS_DIR` = `"res://bombs"`
- `USER_BOMBS_DIR` = `"user://bombs"`

**Public vars**
- `var registry: Dictionary = {}`
- `var load_errors: Array[String] = []`

**Public API**
- `func register(bomb_def) -> void:`
- `func get_bomb(p_id: String):`
- `func count() -> int:`
- `func load_from_disk() -> void:`

---

### `detonation_entry_writer.gd`

`class_name DetonationEntryWriter` · extends `RefCounted` · 232 lines

`godot/scripts/systems/destruction/detonation_entry_writer.gd`

> DetonationEntryWriter — ONE plan entry's real work, and the only place in the whole pipeline that calls `layer.set_cell()`/`erase_cell()` or hands a puff to an overlay. Extracted from `DetonationChoreographer._apply_entry()` on 2026-08-28 for D-3 (`DETONATION_PRESENTATION_MASTER_PLAN` §3), unchanged in behaviour. It exists because the reform replaces the choreographer's PACING, not its writing: §3's table says the cell writes "survive as one loop inside the commit" and the VFX dispatch "survives and MOVES". Two paths now need this code and they have to run from one binary (D-3's gate), so copying it would have created exactly the second place for them to drift — and D-6 would then have to reconcile two versions instead of deleting one file. ⚠️ **KIND IS THE ONLY THING THAT DECIDES WHAT HAPPENS HERE — there is no ordering, no pacing and no frame in this class.** That is what makes it shared: everything the reform is removing lives in the caller. The two families are worth naming because the reform separates them: - **cells** (`destroy`, `expose`, `dented`, `cracked`, `soot`) — mutate the board, and after D-3 they all land in ONE frame; - **VFX** (`smoke`, `ember`, `debris`) — write nothing, and are what the consequence channel animates afterwards.

**Constants / tuning**
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `SMOKE_COLOR` = `Color(0.62, 0.60, 0.57, 0.2)`
- `DEBRIS_FALLBACK_COLOR` = `Color(0.6, 0.6, 0.6)`
- `SURFACE_SPARK_SPEED_SCALE` = `1.3`
- `SURFACE_SPARK_DURATION_SCALE` = `0.6`

**Public vars**
- `var ember_overlay: EmberOverlay = null`
- `var debris_overlay: DebrisOverlay = null`
- `var debris_colors: Dictionary = {}`
- `var smoke_tints: Dictionary = {}`
- `var soot_clean: bool = false`
- `var soot_ramp_cells: Dictionary = {}`

**Public API**
- `func apply(kind: String, entry: Dictionary, voxel_board, smoke_overlay) -> int:`
- `func flush(voxel_board) -> int:`

---

### `detonation_plan_builder.gd`

`class_name DetonationPlanBuilder` · 3570 lines

`godot/scripts/systems/destruction/detonation_plan_builder.gd`

> DetonationPlanBuilder — EXPLOSION_REBUILD_MASTER_PLAN Task 4 (E-PLAN). Builds one `WorldDelta` for a single grenade detonation: all resolution, all exposure fallback, and the single map-wide light-field query, folded into one object a later choreography driver (Task 5/E-WAVE) can play back from `delta.waves` as a pure sequence of `set_cell()`/`erase_cell()` calls with zero further compositing/lookup — the performance idea §2 states once: "no compositing, no lookup, no light rebuild, no allocation happens inside a wave." **P-DELTA (PREDICTION_MASTER_PLAN Task 3, 2026-08-09): this class is now PURE.** It changes nothing — not a tile, not a Voxel — and returns a description of what a detonation WOULD do. `delta.commit()` is what makes it happen, and the caller owns that decision. Everything this pass used to read off freshly-mutated Voxels it now reads through `WorldDelta`'s projection. What this class does NOT do, on purpose: - It never calls `layer.set_cell()`/`erase_cell()` — every VoxelBoard call it makes runs in resolve-only mode (`apply=false`, Task 4's own seam added to `_set_voxel_cell()`/`register_slab()`/ `register_fixed_level()`/`resolve_damage_voxel_swap()`). A voxel's on-screen TILE is only ever resolved, never painted, until a wave chooses to apply the plan entry produced here. - It never writes DAMAGE STATE either, since P-DELTA. `BlastCalculator`'s `commit_damage()` remains the single writer (DESTRUCTION_MASTER_PLAN §3); this pass only ever calls its `simulate_*` half. - It never CALLS `room.record_voxel_damage_to_base()`/increments `_gu_blast_count`/appends a stamped-blast replay list — that is Task 5's job, the same split Task 2/3 already established for their own new parameters. It DOES return the raw material for the first of those (`delta.touched_voxels`, `Array[Voxel]` — every voxel this blast's containers would change the damage_state of, DESTROYED or DENTED/ CRACKED), so Task 5's caller can persist without a second flood/ find_affected_containers pass to re-derive the same set. That list is only meaningful AFTER `commit()`, which is when its caller reads it. - It never schedules or times anything — the plan is a static census of what EVERY wave should eventually paint; Task 5 owns turning that into a 40 ms-cadenced sequence. `ctx` is a plain Dictionary rather than a typed context object, matching the project's existing MinimalRoom precedent (the deleted damage_atom_bake_selftest.gd's) for running real BlastCalculator machinery against either a full `room.gd` or a trimmed selftest scaffold without either needing to know about the other: "edge_registry": EdgeRegistry        (required) "slab_registry": SlabRegistry        (required) "voxel_board": VoxelBoard      (required) "blocked_edges": Dictionary          (optional, default {}) "blocked_cells": Dictionary          (optional, default {}) "lights": Array                      (optional, default [] — real light sources, e.g. RoomBuilder.get_ light_sources()) "shadow_results": Array              (optional, default []) "under_structure": Dictionary        (optional, default {} — VL-D3 "never saw the sun" darkening; derived from the CURRENT geometry if omitted, see _columns_with_structure()) "deep_layer_unlocked": bool          (optional, default false — D2; no live caller drives true yet)

**Constants / tuning**
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `WorldDeltaClass` = `preload("res://godot/scripts/systems/prediction/world_delta.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `RubblePresetsRef` = `preload("res://godot/scripts/systems/destruction/rubble_presets.gd")`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `VoxelLightFieldClass` = `preload("res://godot/scripts/systems/lighting/voxel_light_field.gd")`
- `CRATER_MAX_FACTOR` = `0.40`
- `CRATER_CORE_FACTOR` = `0.30`
- `SMOKE_BLOBS_PER_VOXEL` = `1`
- `PHASE_SETUP` = `0`
- `PHASE_SLICES` = `1`
- `PHASE_JUNCTIONS` = `2`
- `PHASE_PROPS` = `3`
- `PHASE_ROOFS` = `4`
- `PHASE_FLOORS` = `5`
- `PHASE_WALK` = `6`
- `PHASE_BURN` = `7`
- `PHASE_SOOT` = `8`
- `PHASE_LIGHT` = `9`
- `PHASE_PACKAGE` = `10`
- `PHASE_EXPOSE` = `11`
- `PHASE_SOOTWAVE` = `12`
- `PHASE_SMOKE` = `13`
- `PHASE_DONE` = `14`
- `PHASE_NAMES` = `[ "SETUP", "SLICES", "JUNCTIONS", "PROPS", "ROOFS", "FLOORS", "WALK", "BURN", "SOOT", "LIGHT", "PACKAGE", "EXPOSE", "SOOTWAVE", "SMOKE", "DONE", ]`
- `BURN_RADIAL_REACH_VOXELS` = `26.0`
- `BURN_BASE_LIFE_S` = `0.55`
- `BURN_LIFE_JITTER` = `0.60`
- `EMBER_CLIMB_MAX_LEVELS` = `3`
- `EMBER_CLIMB_CHANCE` = `0.55`
- `EMBER_CLIMB_DECAY` = `0.55`
- `EMBER_CLIMB_LIFE_DECAY` = `0.7`
- `EMBER_CLIMB_DELAY_S` = `0.10`
- `EMBER_CLIMB_DELAY_JITTER` = `0.55`
- `EMBER_SEED_STAGGER_S` = `0.20`
- `EMBER_NEIGHBOURS` = `[ Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1), ]`
- `DEBRIS_EFFECTS` = `["dust", "sparks", "chips"]`

---

### `detonation_presenter.gd`

`class_name DetonationPresenter` · extends `RefCounted` · 618 lines

`godot/scripts/systems/destruction/detonation_presenter.gd`

> DetonationPresenter — D-3 of `DETONATION_PRESENTATION_MASTER_PLAN`. **The world changes once, and the EFFECTS are what is animated.** That is the whole inversion (§4). `DetonationChoreographer` animates the WORLD — it spreads 20 ms of cell writes across 24 frames and decorates them — and this replaces it with one frame that writes everything and then N frames that write nothing. It is the only detonation path: the choreographer it replaced was deleted at D-6 (`620f8e3a`). ## What it does NOT contain, which is the point No `flatten_plan()`, no `_sort_key()`, no `KIND_RADIUS_BIAS`, no `front_radius_for()`, no `front_frames`, no `_fade_in_soot()`. Every one of those exists to decide WHEN a cell is written, and there is only one frame that writes cells. §3.1: the ordering problem does not get solved here, it stops existing — `KIND_RADIUS_BIAS` had been re-derived three times. ## The three beats 1. **THE COMMIT — one frame.** Every `destroy`, `expose`, `dented`, `cracked` and `soot` entry, then one flush. From here the board is FINAL. 2. **The consequence channel — N frames, zero cell writes.** `smoke`, `ember` and `debris`, each released at its own time. 3. **The light**, unchanged and still last (§7, the Director's standing ruling: scorch is what the light is about to reveal). ⚠️ **THE SCORCH IS IN THE COMMIT, AND THAT IS WHY `soot_clean` IS FALSE HERE.** §13.4 made the wave write clean geometry because its scorch arrived later in a ramp, and a hole that opened already-scorched then had to be wiped and refilled. With one commit frame there is no later — §7.1 — so the cell writes carry their own soot and `_fade_in_soot()` has nothing left to do. Setting this true would produce a permanently clean crater with no error anywhere.

**Signals**
- `signal finished()`

**Public vars**
- `var is_done: bool = false`
- `var background_step: Callable = Callable()`
- `var background_budget_us: int = 8000`
- `var background_drain_budget_us: int = 16000`
- `var consequence_room = null`
- `var consequence_delta = null`
- `var ring_step_s: float = 0.055`
- `var storey_bias_s: float = 0.020`
- `var jitter_s: float = 0.060`
- `var consequence_max_seconds: float = 0.75`
- `var hit_stop: bool = false`
- `var hit_stop_ceiling_ms: float = 200.0`
- `var light_smoke_slack: int = 4`
- `var light_smoke_max_s: float = 3.5`
- `var soot_fade_frames: int = 5`
- `var soot_start_s: float = 0.0`
- `var soot_step_s: float = 0.075`
- `var effect_budget_us: int = 8000`

**Public API**
- `func set_vfx_targets(ember_overlay: EmberOverlay, smoke_tints: Dictionary = {}, debris_overlay: DebrisOverlay = null, debris_colors: Dictionary = {}) -> void:`
- `func start(plan: Dictionary, voxel_board, smoke_overlay, tree: SceneTree) -> void:`
- `func commit_under_flash(plan: Dictionary, voxel_board) -> float:`
- `func run_hit_stop_tail(voxel_board) -> float:`
- `func prepare(plan: Dictionary) -> void:`
- `func prepare_step(voxel_board, budget_usec: int) -> void:`

---

### `glass_crack.gd`

`class_name GlassCrack` · 512 lines

`godot/scripts/systems/destruction/glass_crack.gd`

> GlassCrack — GLASS_MASTER_PLAN CRACK-02 (§13, G-D14 / G-D24 / G-D26 / G-D27). A round that lands on a pane and does NOT breach the voxel (a weak hit, or a rifle round whose shatter roll was lost) leaves the pane STANDING and crazes the glass around the hole. That is this file: given the pane, the hit and the weapon's hole width, it returns the still-standing glass cells to mark CRACKED and everything the crack SPRITE needs to be placed. PURE by construction — it takes slice lists, never the registry — so the shot path applies the result the way `agent_shot_controller` applies `GlassShatter.plan_pane_shatter()`, and the selftest hands it a synthetic frame (PREDICTION_MASTER_PLAN's rule for `build_plan()`). ⚠️ STATE AND RENDER ARE DECOUPLED HERE, AND THAT IS THE POINT OF CRACK-02. `plan_pane_crack()` decides which voxels enter the CRACKED STATE — a gameplay fact, saved by VL-PERSIST, unrelated to pixels. The RENDER is a `GlassCrackSprite` laid over the pane in the pane's own basis (G-D27), whose reach is `SHEET_SPAN_*` and has nothing to do with the state radius. CRACK-01 conflated the two through a per-cell group plane; that plane is deleted. G-D24 — a cell already covered by a DIFFERENT crack, reached by this fracture, is not crazed: it is DESTROYED (crossed cracks drop the piece) and falls through `GlassFall` like any other break. With no per-cell plane the test is geometric, against the renderer's crack registry (`glass_crack_covering`).

**Constants / tuning**
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `FacadeSampler` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`
- `MANIFEST_PATH` = `"res://ASSETS/materials/glass/fracture_manifest.json"`
- `SHEET_TEMPLATE` = `"res://ASSETS/materials/glass/fracture_glass_%s_%d.png"`
- `ARMORED_SHEET_TIGHT` = `"armored_tight"`
- `ARMORED_SHEET_WIDE` = `"armored_wide"`
- `CRAZE_BUCKET_COARSE` = `["blast_coarse", "blast_mid_70", "blast_mid_90"]`
- `CRAZE_BUCKET_FINE` = `["blast_mid_110", "blast_wild", "blast_fine"]`

---

### `glass_crack_params.gd`

`class_name GlassCrackParams` · extends `RefCounted` · 105 lines

`godot/scripts/systems/destruction/glass_crack_params.gd`

> GlassCrackParams — GLASS_MASTER_PLAN CRACK-02 / G-D27 (§13), as DATA. ONE crack event = ONE of these: every shader parameter the crack carries (the fracture sheet, its span, the pane's clip bounds, the craze field, the occupancy cut, the opening void, the hole-cut dial). `VoxelBoard` keeps it in the crack's record (`rec["params"]` is `params`, by reference), and `GlassCrackMirror3D` gives the record a quad on the pane's plane in the 3D board and copies `params` into it every frame. R3D-END (END-2): this was `GlassCrackSprite`, a Sprite2D laid over the pane in the pane's own canvas basis, with a ShaderMaterial on `glass_crack.gdshader` as the record's 2D consumer. The 2D board is gone, so the node, its transform and its material are too; what the 3D board reads was always only `params` (R3D-9).

**Constants / tuning**
- `PANE_CLIP_SLACK` = `0.5`

**Public vars**
- `var params: Dictionary = {}`
- `var valid: bool = false`

**Public API**
- `func setup(sheet: Texture2D, span: Vector2, pane_lo: Vector2, pane_hi: Vector2) -> void:`
- `func setup_field(sheet: Texture2D, span: Vector2, pane_lo: Vector2, pane_hi: Vector2, tile_span: Vector2, field_origin: Vector2, field_dir: Vector2) -> void:`
- `func set_occupancy(tex: Texture2D, size: Vector2, origin: Vector2) -> void:`
- `func set_opening(tex: Texture2D, origin: Vector2, size: Vector2) -> void:`
- `func set_hole_cut(v: float) -> void:`

---

### `glass_fall.gd`

`class_name GlassFall` · 339 lines

`godot/scripts/systems/destruction/glass_fall.gd`

> GLASS G-D16a — WHERE A SHARD LANDS. GLASS_MASTER_PLAN §5.4 / §18.5. G-D13b answers "does this shard survive where it is"; this answers the other half, "where does the glass that fell end up", and it is deliberately ONE rule rather than one feature per surface: A destroyed glass voxel SCATTERS a few cells from its own column and then falls until it meets the first horizontal surface, and lands there. Base pile, counter top, windowsill, and a skylight dropping a whole storey are then the same code with different geometry underneath — no per-case branch. ── G4-4 / G-D41 + G-D42 — THE SCATTER ────────────────────────────────────── (Director, 2026-09-05: *"A maior parte dos elementos fica na primeira sub-GU mais próxima […] Alguns cacos conseguem vencer até 3 sub-GUs de distância […] uma força vetor que desloca todo o conjunto de cacos mais pra longe, baseado na força e na distância da granada."*) A pane is a vertical sheet, so its voxels project onto a LINE of grid cells — and until G4-4 that line was the whole pile. The scatter spreads it into a band: most shards on the pane's own column, fewer one cell out, a tail reaching `scatter_max_cells()` (G-D41's "3 sub-GUs"). A sub-GU is one voxel cell (G-D41), so every distance here is in cells, not GUs. The symmetric draw covers "perpendicular to the pane BOTH ways and along the run" by construction — for any pane orientation one grid axis is the run and the other is perpendicular, and an isotropic symmetric offset spreads both the same. So this file never needs the pane's face; it only needs a DIRECTION for the shockwave, and the caller hands that in `impulse`. `impulse` — `{from: Vector2, strength: float, lift: float}` in GRID space, from the bomb's own `ring_multipliers` falloff (G-D42 — no second force model). At zero impulse the scatter is symmetric; a near grenade shifts the band's mean downrange and, per-shard-scaled, spreads it wider ("caírem mais longe, mais espalhados"). `lift` is the skylight term and is UNEXERCISED by any real map — G-D16c/d is unbuilt, CEILING glass renders opaque and has no `pane_id`, so no skylight can shatter yet. It is authored with a synthetic test rather than quietly, so it does not become a fourth built-but-never-triggered feature. ⚠️ THE SCATTER OFFSET IS HASHED IN GRID SPACE, NOT BASE SPACE, and that is correct here rather than a shortcut. The result becomes STATE at `commit()` — the G6 pile is recorded in base coords and never recomputed, only re-laid (`Room._respawn_base_shards()`) — exactly as the un-scattered landing already was. The hash only has to be stable across the many `build_plan()` calls of one event, and the cursor is on one target throughout, so the grid key is. PURE, and that is not decoration. It takes a surface INDEX, never the SlabRegistry, so the selftest can hand it a synthetic counter and prove the rule without building a map — the same contract PREDICTION_MASTER_PLAN holds `build_plan()` to, and the same one `GlassShatter.collect_anchor_positions()` already follows. ⚠️ This module decides WHERE, never WHETHER anything is drawn. G6 (`Room.record_glass_shards()`) turns a landing into a floor pile decal and G6b-2 (`Room.spawn_glass_rain()`) into the falling shards; both are BUILT and consume this file's output. This module stays pure and knows about neither.

**Constants / tuning**
- `FacadeSamplerClass` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `NO_LANDING` = `-1`
- `INDEX_STEP_CELLS` = `2048`

---

### `glass_opening.gd`

`class_name GlassOpening` · 389 lines

`godot/scripts/systems/destruction/glass_opening.gd`

> GLASS CRACK-04 / G-D34 — THE FAMILY OF OPENINGS. (Director, 2026-09-04: *"Vamos usar formatos simples internos conhecidos, como os 4 sugeridos anteriormente, e outros para os buracos maiores. Criamos uma família de aberturas para serem escolhidas. Os decals se adaptam a esses formatos internos, podendo variar completamente do buraco para fora. Dessa forma já sabemos como construir o buraco sempre, independente de como vai ser o decal."*) ── WHAT AN OPENING IS ────────────────────────────────────────────────────── A closed polygon in the PANE's own (run, level) space, in VOXEL units, centred on the struck cell's CENTRE. Its interior is the hole. That single shape is the whole contract: * a glass cell entirely inside it is ERASED; * a cell the boundary CROSSES keeps only the glass outside the polygon — the intrusion into that cell's border the Director asked for; * a cell entirely outside is untouched; * and the crack sheet's inner void is this same polygon, so the hole's total shape and the decal's internal shape are equal by construction. ⚠️ THE OPENING IS THE AUTHORITY, NOT THE ART — AND THAT IS THE POINT OF THE FAMILY. The previous ruling (*"o decal é o dono da forma"*) was refined the same day for a concrete reason: if the shape lived in the sheet's pixels, the voxel side would have to RECOVER it (flood-fill the central black region, which is exactly what I was measuring when the Director stopped me), and the hole could not be built at all until that class's art existed. Measured on the two sheets that do exist: `fracture_glass_tight`'s void is **0.29 voxels** across and `fracture_glass_wide`'s is **2.02** — both well-defined, and both irrelevant, because a known family means *"já sabemos como construir o buraco sempre, independente de como vai ser o decal"*. The decal adapts to the opening; beyond the opening it is free to be anything. ⚠️ CHOSEN BY HASH, NEVER BY `randf()` — B4's rule, and G-D32's for the same reason one level up. The opening is re-picked whenever the geometry is rebuilt (a perspective flip, a load), so an RNG would reshape a standing hole every time the camera turned. The key must be BASE-space; `pick()` takes the key rather than building one, because the renderer has no base-space knowledge and the room does (`PerspectiveMapper.cell_to_base`).

**Constants / tuning**
- `FacadeSamplerClass` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `COVERAGE_SAMPLES` = `33`
- `MIN_VALLEY` = `0.708`
- `FAMILY` = `{ ## A — "bico fundo": the long-spiked star, the silhouette the build has been ## making since CRACK-03. "star_deep":    {"lobes": 8, "r_out": 1.90, "r_in": 0.75, "phase": 0.0, "size": "small"}, ## B — "bico raso": the same star pulled in to half the reach. "star_shallow": {"lobes": 8, "r_out": 1.30, "r_in": 0.74, "phase": 0.0, "size": "small"}, ## C — "entalhe em V, cantos ficam": four points on the orthogonals only, so ## the diagonal corners of the struck cell's neighbours are never reached. "notch_v":      {"lobes": 4, "r_out": 1.70, "r_in": 0.76, "phase": 0.0, "size": "small"}, ## D — "chanfro 45 graus": the compact one. `r_in = r_out · cos(π/8)` makes it ## a regular octagon rather than a star. "chamfer_45":   {"lobes": 8, "r_out": 0.80, "r_in": 0.739, "phase": 0.3927, "size": "small"}, ## The large members. Same language, more reach — a rifle or a shotgun breach ## is not a different mechanism, only a bigger polygon. "star_deep_wide":  {"lobes": 8, "r_out": 3.20, "r_in": 1.05, "phase": 0.0, "size": "large"}, "star_ragged_wide": {"lobes": 11, "r_out": 2.80, "r_in": 1.20, "phase": 0.19, "size": "large"}, "chamfer_45_wide": {"lobes": 8, "r_out": 2.10, "r_in": 1.94, "phase": 0.3927, "size": "large"}, ## ── THE IRREGULAR MEMBERS (Director, 2026-09-04: *"algumas mais esquisitas, ## com um chunk grande faltando, angulos irregulares"*, on three references — ## a real bullet impact and two shard renders). ────────────────────────── ## ## ⚠️ EVERY RADIUS STILL CLEARS `MIN_VALLEY`. An asymmetric opening is one ## whose LARGE side is much larger, never one whose small side vanishes: the ## struck voxel is gone whole either way, so a radius under 0.708 would ask ## to keep a corner of it. [16] holds the line for these the same as the rest. ## ## `chunk_bite` — one big smooth chunk gone from a single quadrant, the rest a ## tight ragged rim. The asymmetry IS the shape. ## ## ⚠️ THE READ COMES FROM THE JUMP BETWEEN ADJACENT RADII, NOT FROM THE RANGE. ## The first pass at these two used 16 vertices easing smoothly from 4.2 down ## to 1.0, a 4:1 range — and both rendered as ROUND BLOBS ## (`glass_openings_family_2026-09-04.png`, first version). Every reference the ## Director sent is made of long STRAIGHT fracture edges, and a straight edge ## is what you get when two adjacent vertices are far apart in radius: the ## chord between them cuts across. Fewer vertices, bigger jumps. "chunk_bite": {"size": "small", "phase": 0.55, "radii": [ 2.90, 3.10, 1.00, 0.85, 1.60, 0.80, 1.10, 0.78, 0.90, 2.20]}, ## `star_wild` — irregular in BOTH axes: spikes of unequal length at unequal ## angles, so no two arms of the hole read as a pair. "star_wild": {"size": "small", "phase": 0.11, "radii": [ 2.10, 0.80, 1.30, 0.75, 2.60, 0.90, 1.00, 0.76, 1.70, 0.80, 2.30, 0.85], "angles": [ 0.00, 0.06, 0.13, 0.21, 0.27, 0.35, 0.44, 0.51, 0.60, 0.68, 0.79, 0.90]}, ## `shard_fan_wide` — the many-thin-spikes read of the third reference: a ## dense fan of long slivers, each a different length. "shard_fan_wide": {"size": "large", "phase": 0.0, "radii": [ 3.40, 1.10, 2.60, 1.05, 3.90, 1.20, 2.20, 1.00, 3.10, 1.15, 3.60, 1.05, 2.40, 1.10, 3.30, 1.00, 2.80, 1.20, 3.70, 1.10]}, ## `crescent_wide` — the first reference's silhouette: a huge chunk taken out ## of one side with a long sweeping edge, the far side barely opened. "crescent_wide": {"size": "large", "phase": 0.30, "radii": [ 4.30, 3.90, 1.15, 1.00, 1.40, 1.05, 0.95, 1.20, 1.00, 1.60, 2.60, 3.90]}, ## `gash_wide` — the one shape class the other eleven did not have: ELONGATED. ## Every other member is roughly radial, so a map of them reads as twelve sizes ## of the same idea. This one runs long on one axis and stays tight on the ## other, with the sides jagged rather than parallel — a pane that split along ## a line rather than a round that punched through it. "gash_wide": {"size": "large", "phase": 0.08, "radii": [ 3.60, 1.50, 2.20, 0.90, 1.10, 0.85, 2.90, 3.80, 1.30, 0.90, 1.00, 0.80, 1.90, 1.20]}, }`
- `POOLS` = `{ "small": ["star_deep", "star_shallow", "notch_v", "chamfer_45", "chunk_bite", "star_wild"], "large": ["star_deep_wide", "star_ragged_wide", "chamfer_45_wide", "shard_fan_wide", "crescent_wide", "gash_wide"], }`
- `MASK_TEXELS_PER_VOXEL` = `24`
- `MASK_PAD` = `0.25`

---

### `glass_shard_shapes.gd`

`class_name GlassShardShapes` · 568 lines

`godot/scripts/systems/destruction/glass_shard_shapes.gd`

> GLASS G4-1 / G-D38 + G-D39 + G-D44 — THE SHARD SHAPE FAMILY. (Director, 2026-09-05: *"Precisamos de alguns voxels especiais, nos mesmos moldes que usamos para fazer as aberturas das balas, com formatos bem irregulares e angulosos"*, and *"os demais voxels também se transformam em uma multidão de partículas com formatos irregulares, que na verdade vão ser só umas 5 shapes"*.) ── ONE FAMILY, TWO CONSUMERS (G-D38) ──────────────────────────────────────── Those two sentences describe the SAME five shapes, and saying so once is what keeps this cheap: * `polygon(id)` — the free fragment, jagged all round. Rasterised into a 5-cell atlas, it is one instance of the falling rain's MultiMesh. * `anchored_polygon(id, mask, flop)` — the same member rotated to face the material it hangs from, pushed into that edge and CUT FLAT there. It cuts a voxel atom's alpha, exactly as `GlassOpening` already cuts a bullet hole's rim, and it is the remnant stuck in the frame. ⚠️ **THIS CANNOT BE `GlassOpening` WITH THE TEST INVERTED.** An opening's INTERIOR is removed; a fragment's interior is what is KEPT. Reusing those members the other way round gives remnants shaped like the NEGATIVE of a bullet hole — a ring, or a cell with a star-shaped bite out of it — which is the opposite of *"irregulares e angulosos"*. Same authoring language, different family, and the two never share a member. ⚠️ **THE ATTACH EDGE IS STRAIGHT, AND THAT IS PHYSICS, NOT A SHORTCUT.** A remnant is the glass that survived inside its own cell, and it meets the frame at the CELL BOUNDARY, which is a straight line. So `anchored_polygon()` clips at that plane: flat where it is held, jagged everywhere it broke. ⚠️ **G-D39 — ORIENTED BY THE ANCHOR, NEVER FREELY ROTATED.** The four-neighbour test in `GlassShatter.plan_pane_shatter()` has already decided which side is solid. A jagged fragment placed without regard to it floats in the middle of the opening with its solid corner facing away from the brick — the detail that would make the whole feature read as decoration rather than as physics. ── THE SIZE LAW (G-D44) ───────────────────────────────────────────────────── *"os cacos se subdividem todos em partes com tamanhos entre 1 e 1/2 voxel."* Every member is authored to fit inside one voxel, and an instance asks for a TARGET SIZE in `TARGET_MIN..TARGET_MAX` which `size_scale()` converts to that member's own multiplier — so the band is exact for every member rather than approximate for most. The member's own invariant is what `glass_shard_shapes_selftest` pins: * `EXTENT_MAX` — never wider or taller than one voxel, either axis; * `MAJOR_MIN` — and its long axis reaches at least half a voxel; * `AREA_MAX` — never a filled cell. A member at area 1.0 IS the square this whole feature exists to remove. * `ASPECT_MAX` and `FILL_MIN` — and not degenerate: not a splinter, not a spider. ⚠️ Two bounds, not one: see the constants' own note, where a single absolute area floor rejected the family's one deliberately elongated member and a single fill ratio then let a 10:1 needle straight through. * `ANGULAR_JUMPS` — at least this many adjacent-vertex pairs whose radii differ by `ANGULAR_RATIO`. ⚠️ **The angular read comes from the JUMP between adjacent radii, not from the range of them** — a straight fracture edge is the chord between two vertices at very different radii, and `GlassOpening` paid for this lesson once already with sixteen smoothly-eased vertices that rendered as round blobs. ⚠️ CHOSEN BY HASH, NEVER BY `randf()` — B4's rule. A remnant is re-picked whenever the geometry is rebuilt (a perspective flip, a load), so an RNG would reshape a standing fragment every time the camera turned. The rain does not need this for correctness (G-D43: it rests nowhere), but it keeps it anyway, because a `randf()` field cannot host a pixel gate and a hashed one can.

**Constants / tuning**
- `FacadeSamplerClass` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `EXTENT_MAX` = `1.0`
- `MAJOR_MIN` = `0.50`
- `AREA_MAX` = `0.58`
- `ANGULAR_RATIO` = `1.55`
- `ANGULAR_JUMPS` = `2`
- `ASPECT_MAX` = `3.0`
- `FILL_MIN` = `0.22`
- `ANCHOR_RUN_POS` = `1`
- `ANCHOR_RUN_NEG` = `2`
- `ANCHOR_LEVEL_POS` = `4`
- `ANCHOR_LEVEL_NEG` = `8`
- `ANCHOR_DIRS` = `{ ANCHOR_RUN_POS: Vector2(1.0, 0.0), ANCHOR_RUN_NEG: Vector2(-1.0, 0.0), ANCHOR_LEVEL_POS: Vector2(0.0, 1.0), ANCHOR_LEVEL_NEG: Vector2(0.0, -1.0), }`
- `FAMILY` = `{ ## A — the classic fragment: one long point, a broad back. "wedge": {"phase": 0.06, "radii": [ 0.30, 0.24, 0.50, 0.20, 0.34, 0.19, 0.29]}, ## B — elongated. Every other member is roughly radial, so without this one a ## map of them reads as four sizes of the same idea: a pane splits along a ## LINE as often as it punches out a disc. ## ## ⚠️ THE FIRST VERSION OF THIS MEMBER WAS A FOUR-POINTED STAR, NOT A SPLINTER, ## and every number passed. It had radii alternating 0.50 / 0.13 at EVENLY ## SPACED angles, which is a sparkle — the shape had the elongation in its ## radii and none in its outline, because two long points opposite each other ## on a symmetric ring make a cross, not a shard. Elongation lives in the ANGLE ## table: the long radii sit at 0.00 and 0.50 turns and everything between them ## is short, so the outline itself runs long. Found by looking at the capture; ## the gate had flagged it as the lowest fill ratio in the family and I read ## that as "it is thin", which was the symptom and not the shape. ## ⚠️ AND THE SECOND VERSION WAS A SMOOTH LENS. Ten vertices whose radii eased ## from 0.50 down to 0.15 and back gave a convex almond — elongated, and with ## nothing on its flanks that reads as a break. The elongation has to come from ## the angle table AND the flanks have to zigzag, so the radii alternate along ## them instead of easing. "sliver": {"phase": 0.0, "radii": [ 0.50, 0.19, 0.29, 0.15, 0.25, 0.14, 0.21, 0.38, 0.16, 0.27, 0.13, 0.23, 0.15, 0.30], "angles": [0.00, 0.06, 0.13, 0.20, 0.27, 0.34, 0.42, 0.50, 0.57, 0.64, 0.71, 0.79, 0.86, 0.93]}, ## C — blocky: three broad faces with hard corners between them, the piece that ## came away along two existing cracks. ⚠️ Its radii used to be 0.31 / 0.20, ## a ratio of 1.55 — exactly ANGULAR_RATIO, so it counted as angular and read ## as a rounded hexagon. `angular_jumps()` is a floor, not a target. "chip": {"phase": 0.19, "radii": [ 0.34, 0.15, 0.30, 0.17, 0.36, 0.14]}, ## D — asymmetric, with a concave bite out of one flank. The bite IS the shape. "hook": {"phase": 0.42, "radii": [ 0.47, 0.42, 0.14, 0.19, 0.44, 0.24, 0.36, 0.16, 0.30]}, ## E — one long straight edge against a jagged opposite side: the piece that ## broke along an existing crack on one flank only. "blade": {"phase": 0.27, "radii": [ 0.49, 0.46, 0.17, 0.29, 0.15, 0.34, 0.18, 0.44], "angles": [0.00, 0.09, 0.28, 0.40, 0.52, 0.66, 0.80, 0.91]}, }`
- `IDS` = `["wedge", "sliver", "chip", "hook", "blade"]`
- `ATLAS_CELL_PX` = `64`
- `ATLAS_MARGIN` = `0.10`
- `ATLAS_SUPERSAMPLE` = `3`

---

### `glass_shatter.gd`

`class_name GlassShatter` · 946 lines

`godot/scripts/systems/destruction/glass_shatter.gd`

> GlassShatter — GLASS_MASTER_PLAN §5.1 (REWRITTEN 2026-08-31), G-D11. The whole-pane shatter is a PER-PROJECTILE ROLL scaled by power, NOT a single `pane_shatter_punch` threshold. Every pellet or round that lands on a pane rolls its OWN chance `p_shatter(glass_punch)` to take the pane — or a region larger than its own hole (G-D12, the region flood — Stage B). A shotgun's 24 pellets each roll and the pane's odds compound with the count, and it is legitimately possible that none of them shatter it. `glass_punch` is exactly `ShotPunchTable.compute(weapon.punch, "glass", …)` — the same coefficient the local hole already uses. At neutral skill / point blank / neutral luck it is `PUNCH_GAIN(3.0) · weapon.punch / RESISTANCE["glass"](0.4)`. THE CURVE: a shifted, renormalised logistic. The shift-and-clamp is what guarantees the "near-flat bottom" the Director asked for — a plain logistic's low tail never reaches zero, so an smg round would still shatter panes a few percent of the time. `s(p) - SHATTER_C` clamped at zero kills that tail outright; `/ (1 - SHATTER_C)` renormalises so the top still approaches `SHATTER_P_MAX`. s(p) = 1 / (1 + e^(-SHATTER_K · (p - SHATTER_X0))) p_shatter(p) = clamp( SHATTER_P_MAX · (s(p) - SHATTER_C) / (1 - SHATTER_C), 0.0, SHATTER_P_MAX ) DIRECTOR-APPROVED TARGET DISTRIBUTION (2026-08-31, neutral skill/luck), pinned by `glass_shatter_selftest` reading the shipped weapon JSONs within a tolerance — so a later balance edit to a weapon's `punch` fails the suite rather than silently turning a pistol into a pane-breaker: | round               | glass_punch | P(shatter) target | this curve | |---------------------|-------------|-------------------|------------| | smg                 | 1.65        | ~0%               | 0.6%       | | shotgun pellet (1)  | 1.80        | ~2%               | 2.0%       | | pistol              | 2.10        | ~2.5%             | 5.5%       | | revolver            | 2.63        | ~16%              | 14.3%      | | assault rifle       | 3.75        | ~44%              | 43.8%      | | sniper              | 5.25        | ~81%              | 81.1%      | | shotgun blast (24×) | —           | ~38%              | 38.2%  = 1 - (1 - 0.020)^24 | The flat bottom is load-bearing: it is what keeps a shotgun's VOLUME (24 rolls at ~2%) its advantage over a pistol's single ~5% roll, and it is what keeps "none of the 24 shattered it" a real outcome. Pistol lands a touch high (5.5% vs 2.5%) — the target has a very sharp knee between punch 2.1 and 2.63 that no smooth sigmoid catches; `SHATTER_C` is the knob for it and the Director calibrates against real play (Director, 2026-08-31: *"Boa — fixar como está"*). ALL TUNABLES ARE `static var`, not `const` (architecture Rule 1, and the same reason ShotPunchTable's are): this file is a balancing lever the Director dials at runtime.

**Constants / tuning**
- `FacadeSamplerClass` = `preload("res://godot/scripts/systems/facade_sampler.gd")`
- `ShotPunchTableClass` = `preload("res://godot/scripts/systems/destruction/shot_punch_table.gd")`
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `ShardShapesClass` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`

---

### `glass_support.gd`

`class_name GlassSupport` · 185 lines

`godot/scripts/systems/destruction/glass_support.gd`

> GlassSupport — GLASS_MASTER_PLAN G-S1, G-D50 / G-D51 / G-D52 (Director, 2026-10-09): which surviving glass no longer stands. PURE: it reads the packed `VoxelStore` and returns claims; it writes nothing. `Room.schedule_glass_collapse()` stages the fall. THE RULE. · G-D50 — a pane voxel stands when it is connected, through glass, to something that HOLDS it: a non-glass material touching it in the pane's own plane (the floor under it, a frame, a wall, a band) — glass holds glass, cracked or pristine. A piece connected to nothing falls: the floating remnants a second grenade left behind (2026-10-09). · G-D51 — a glass column with nothing under it hangs off its neighbours for about ONE GU (`CANTILEVER_VOXELS`) from the nearest held column; height adds pressure (`HEIGHT_PRESSURE` voxels of reach lost per level above the pane's bottom), and a hashed jitter keeps the break line from being a ruler. Both sides count: a column held from neither side falls. THE MODEL. A 0-1 walk over the pane's voxels in its own plane: a VERTICAL step costs 0 (a column hangs from, or stands on, its own glass), a LATERAL step costs 1. Sources are the held voxels. A voxel's cost is how far, sideways, it is from a held column. Unreached, or past its own reach, it falls; the walk is redone on what is left until nothing more goes (a column that only stood through a falling one goes too). THE ORDER (G-D52): farthest from the support first, lower before higher — `score` = cost + DOWN_WEIGHT x levels below the top. A SKYLIGHT (ROOF RF-1 step 6, 2026-10-14: a wide glass roof left its front edges hanging over walls that were gone): a horizontal pane voxel has no free step: both in-plane axes (x, y) cost 1, it is HELD by a non-glass claim under it, over it or beside it (a wall's top, a frame), and it hangs the same one GU off the nearest held voxel, with no height pressure (`run_step` -1 marks it).

**Constants / tuning**
- `UNREACHED_COST` = `1000.0`
- `DOWN_WEIGHT` = `0.25`
- `MAX_PASSES` = `4`

---

### `material_resistance_table.gd`

`class_name MaterialResistanceTable` · 261 lines

`godot/scripts/systems/destruction/material_resistance_table.gd`

> MaterialResistanceTable — DESTRUCTION_MASTER_PLAN Part 3, extended by D22. How much of a ring-group's voxels convert to DESTROYED vs DENTED vs CRACKED for a given wall/roof/floor material. D21 (EXPLOSION_REBUILD_MASTER_PLAN, 2026-08-06): material properties are registered dynamic data, never hardcoded and never map-coupled — the old `const TABLE` literal is gone. Data now lives in `res://materials/*.json` (+ `user://materials/*.json`, user wins on collision), the same files `MaterialRegistry` reads for render properties — one row per material, one file per material, no duplication between the two readers. This file keeps its original static-accessor API (`destroy_factor`/`dent_factor`/ `crack_factor(material_id) -> float`, same defaults) so every existing call site (BlastCalculator, selftests) is untouched — only the data source changed, lazily loaded and cached on first access. Ordering (resistance to destruction, most -> least), per Director (2026-07-30 session): metal > stone > concrete > wood. Values are first-pass placeholders — a balancing lever (D6), not researched constants; expect these to be retuned once real captures show the effect.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `MaterialRowsRef` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `RES_MATERIALS_DIR` = `"res://ASSETS/materials"`
- `USER_MATERIALS_DIR` = `"user://materials"`
- `DEFAULT_DESTROY_FACTOR` = `0.5`
- `DEFAULT_DENT_FACTOR` = `0.0`
- `DEFAULT_CRACK_FACTOR` = `0.0`
- `DEFAULT_FLAMMABILITY` = `0.0`
- `DEFAULT_BURN_CONSUMPTION` = `0.0`
- `DEFAULT_SMOKE_CHANCE` = `1.0`
- `DEFAULT_SUPPORT_REACH` = `96.0`

---

### `pane_frame.gd`

`class_name PaneFrame` · 62 lines

`godot/scripts/systems/destruction/pane_frame.gd`

> ROOF RF-1 step 3b (ROOF_MASTER_PLAN, 2026-10-11) — a glass pane's own frame: two in-plane axes (u, v) and the coordinate the plane is fixed at. The glass machinery was written for a VERTICAL pane, in (run, level) with the cross axis fixed; a SKYLIGHT is a HORIZONTAL pane, in (x, y) at one level. Every consumer that turns a cell into pane coordinates asks here, so a vertical pane and a skylight share one code path instead of the skylight getting a copy of it. `face` is the pane's face as the store and the hosts carry it: a `Face` (NW 0, NE 1, SE 2, SW 3) for a vertical pane, or `HORIZONTAL` (4 = `VoxelStore.PANE_HORIZONTAL - 1`) for a skylight. A vertical pane on NE / SW runs along X (its normal is Y), one on NW / SE along Y (`GlassPaneGrouper`'s `Vector2i(absi(fd.y), absi(fd.x))`).

**Constants / tuning**
- `HORIZONTAL` = `4`

---

### `rubble_presets.gd`

`class_name RubblePresets` · extends `RefCounted` · 274 lines

`godot/scripts/systems/destruction/rubble_presets.gd`

> RubblePresets — how a voxel a shot broke crumbles (ROOF_MASTER_PLAN R-D9, Director 2026-10-12). A broken voxel is replaced, on the frame the round lands, by a block of DIVISION³ sub-voxels sitting exactly where it was (the hole is never shown before they go). The whole block then crumbles out of the wall and piles on the floor. HOW it crumbles is one of three fall presets (the project's three-variant scheme), picked per voxel by a B4 FNV-1a hash of its cell, so the same wall breaks the same way on every run: 0 TOPPLE — the top layer leaves first, the block peels down from above; 1 SLUMP  — the bottom gives first and the block sags almost straight down at the wall's foot; 2 SPILL  — the face nearest the shooter leaves first and the block spills further out. A preset gives each sub-voxel a release delay (seconds after the hold) and a multiplier on its push. `SPEED` scales a material's push (concrete crumbles, wood and board spill further). `var`, rule 1.

**Constants / tuning**
- `DIVISION` = `4`
- `VARIANTS` = `3`
- `TOPPLE` = `0`
- `SLUMP` = `1`
- `SPILL` = `2`
- `FLY` = `0`
- `STAY` = `1`
- `GONE` = `2`
- `BLOCKS_PER_FRAME` = `5`
- `ISLAND_NEIGHBOURS` = `3`

---

### `shot_hit_roll.gd`

`class_name ShotHitRoll` · 70 lines

`godot/scripts/systems/destruction/shot_hit_roll.gd`

> ShotHitRoll — WEAPON_MASTER_PLAN D12's FIRST roll: does the shot hit the actor it was aimed at? The second roll (how much damage) is ShotPunchTable's and has shipped since 2026-08-02; this is the half that never existed. WHY IT EXISTS AS A REAL SEAM RATHER THAN AN `if false`. §6c Part C, in the Director's own scoping of this wave: the agent *"erra sempre o alvo (por enquanto)"* — but the always-miss has to run THROUGH the roll and force its outcome, not around it. A caller that skipped straight to the wall-damage path would be a second code path to delete the day the hit lands, and the deletion is the part that goes wrong. Forcing the outcome instead means the hit path is one enum away. WHAT IS DELIBERATELY NOT HERE. D12 is explicit that hittability is a STATS concern decoupled from what the sprite looks like: agent skill, cover, shadow, weapon level, powerups. None of those stats exist on any actor yet, so `chance_for()` below is a single named seam returning a placeholder, in the same spirit as WeaponBenchController._agent_skill() — one obvious place for the real terms to land, rather than a literal smeared across call sites. D32 will make the number player-facing (the cyclable target list's hit percentage). That is combat-phase surface and explicitly NOT this wave; the function it will read is this one. Tunables are `static var`, never `const` — architecture rule 1, and this file is a balancing lever like every other table beside it.

---

### `shot_punch_table.gd`

`class_name ShotPunchTable` · 434 lines

`godot/scripts/systems/destruction/shot_punch_table.gd`

> ShotPunchTable — DESTRUCTION_MASTER_PLAN D30 (Director, 2026-08-02). ONE scalar decides everything a single projectile does to the scenery: punch = PUNCH_GAIN x weapon_punch x skill x distance x luck / resistance Every factor is centred on 1.0, so a `punch` printed to the console is directly readable: 1.0 is "neutral shot, neutral agent, point blank, average luck, neutral material". That readability IS the requirement — Director: *"precisamos criar um coeficiente de destruição que seja fácil de mensurar e configurar."* WHY A NEW RESISTANCE TABLE INSTEAD OF MaterialResistanceTable's factors: those three numbers were calibrated as GROUP FRACTIONS ("what share of a ring group converts to this tier") and are consumed that way by apply_container_damage(). Reading them as a single-point divisor silently changes what they mean — metal's destroy_factor 0.05 would make a sniper round land below even the CRACKED threshold, i.e. bullets stop marking metal at all. Repurposing numbers tuned for another model is exactly the data-shape assumption CLAUDE.md's evidence rules warn about, so the point model gets its own explicit, separately tunable row set. All tunables are `static var`, not `const`: this whole file is a balancing lever (D6) and the Director asked for it to be configurable, which a `const` would prevent at runtime.

---

### `soft_sheet_presets.gd`

`class_name SoftSheetPresets` · extends `RefCounted` · 37 lines

`godot/scripts/systems/destruction/soft_sheet_presets.gd`

> SoftSheetPresets — the numbers a soft roof falls with, per material (ROOF_MASTER_PLAN v0.28; the lab that fixed them is `tools/research/cloth_lab/`). Tuned by eye on the awning of ROOF_LAB, like every other `*Presets` table: `var`, so a calibration can move them.

---

### `structural_support.gd`

`class_name StructuralSupport` · extends `RefCounted` · 175 lines

`godot/scripts/systems/destruction/structural_support.gd`

> StructuralSupport — what has NO SUPPORT falls (ROOF_MASTER_PLAN R-D12, Director 2026-10-16: "todo elemento do mundo sem sustentação cai, independente da natureza ou do material"). PURE: it reads a `ClaimGrid` and answers; nothing here writes the world. SUPPORT (R-D12; G3 refines ruling 1, Director 2026-10-17: "cola lateral por material"): a standing voxel is HELD when a path of standing voxels (six faces) leads from it to the GROUND PLANE (or to a cell anchored by design). Contact UP and DOWN is free glue; each SIDEWAYS step costs 1 / `support_reach` of the material (concrete hangs 8 GU, wood 3, plywood 2, cardboard 1 GU; `MaterialResistanceTable.support_reach`) and a path may cost 1.0 in all: what hangs further than its material allows lets go. `is_grounded` below is the old full-glue question (the cloth's held rule); `unsupported` is the weighted one. A post whose foot a blast took is a chain with no end at the ground; a voxel left floating in the air has no chain at all. The walk is memoised across every voxel it meets, so a wall (thousands of voxels) is walked once; it goes downhill first (the way to the ground). G1 (the first stage) asks it about PROPS and posts only (`Room.schedule_structural_support`); G2 folds roofs and glass into the same walk, G3 walls.

**Constants / tuning**
- `NEIGHBOURS` = `[Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]`
- `BUDGET` = `1920`
- `LATERAL_MARGIN` = `100`
- `UP_MARGIN` = `40`
- `MAX_FOUND` = `120000`

---

### `voxel_weakness.gd`

extends `RefCounted` · 63 lines

`godot/scripts/systems/destruction/voxel_weakness.gd`

> VoxelWeakness — the voxels a corrosive liquid has eaten into (M6, Director 2026-10-19: corrosion WEAKENS a voxel). A weakened voxel keeps its look (the corrosion mark is its CRACKED decal) and its place, but breaks easier: a shot or a pellet that lands on it punches `punch_gain` times harder, and a blast ring that reaches it (destroy weight above zero) takes it whole. It is a sparse set keyed by the voxel's addressing (`grid_pos.x`, `grid_pos.y`, `level`), the same key `Room._base_damage` uses, so it survives rotation (camera-only) and rides the checkpoint (`SaveState` "weakened"). Static, like the other catalogues the destruction code reads: one world at a time, the room clears it with the map. No class_name on purpose: a new class_name is invisible to a headless run until the editor rebuilds the global class cache (callers preload this file).

**Constants / tuning**
- `MAX_CELLS` = `100000`

---

### `weapon_def.gd`

`class_name WeaponDef` · 308 lines

`godot/scripts/systems/destruction/weapon_def.gd`

> WeaponDef — weapon definition resource. WEAPON_MASTER_PLAN Part 1 (D1/D2/D7). Mirrors BombDef's shape exactly (plain object + from_json() factory, not a Godot Resource), which itself mirrors PropDef — the fourth use of one proven pattern, not a new one. D1: a weapon that touches the scenario declares a DELIVERY SHAPE plus a STEP FALLOFF TABLE. `step_multipliers` is the generalisation of BombDef.ring_multipliers: index 0 is the weapon's own GU (full effect), each further index one step outward along whatever "outward" means for that shape, and the table's LENGTH is the weapon's range. What varies between a grenade, a shotgun and a rifle is only what one step means: RADIAL — a wall-aware BFS ring (BlastCalculator.flood_gu_rings) CONE   — the same BFS, gated to a wedge around a facing (flood_gu_cone) LINE   — penetration depth along a ray (not built yet) NONE   — no voxel damage at all; the effect belongs to perception/noise/AI Deliberately carries only fields something actually consumes today. Rarity, firerate, ammo and AP cost are NOT here — WEAPON_MASTER_PLAN D9 defers them, and a speculative field that nothing reads is a field that rots. (The burst of an automatic, `burst_*`, is the one rate here: the shot plays and lands by it, its numbers provisional until GAMEPLAY-01.)

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `DELIVERY_RADIAL` = `"RADIAL"`
- `DELIVERY_CONE` = `"CONE"`
- `DELIVERY_LINE` = `"LINE"`
- `DELIVERY_NONE` = `"NONE"`
- `VALID_DELIVERIES` = `[ DELIVERY_RADIAL, DELIVERY_CONE, DELIVERY_LINE, DELIVERY_NONE, ]`
- `FX_FLASHES` = `["powder", "energy", "none"]`
- `FX_PROJECTILES` = `["tracer", "bolt", "dart", "probes", "hook", "flare"]`

**Public vars**
- `var id: String`
- `var delivery: String = DELIVERY_NONE`
- `var step_multipliers: Array[float] = []`
- `var cone_half_angle_deg: float = 0.0`
- `var destroy_multiplier: float = 1.0`
- `var punch: float = 1.0`
- `var projectile_count: int = 1`
- `var blowout: float = 1.0`
- `var soot_radius: int = 3`
- `var gameplay: Dictionary = {}`
- `var tags: Array[String] = []`
- `var model_path: String = ""`
- `var surface_materials: Dictionary = {}`
- `var hand_bone: String = "RightHand"`
- `var hand_pos: Vector3 = Vector3.ZERO`
- `var hand_scale: float = 1.0`
- `var size_certified: String = ""`
- `var muzzle: Vector3 = Vector3.INF`
- `var held_as: String = "shotgun"`
- `var held_like: String = ""`
- `var draw: String = ""`
- `var idle: String = ""`
- `var swing: String = ""`
- `var held_rel_figures: Dictionary = {}`
- `var fx_flash: String = "powder"`
- `var fx_case: bool = true`
- `var fx_projectile: String = "tracer"`
- `var fx_color: Color = Color(1.0, 0.93, 0.72)`
- `var fx_part: String = ""`
- `var fx_string: String = ""`
- `var fx_spin: String = ""`
- `var burst_count: int = 1`
- `var burst_interval_s: float = 0.0`
- `var burst_climb_deg: float = 0.0`
- `var burst_kick: float = 1.0`

**Public API**
- `func is_launcher() -> bool:`
- `func is_melee() -> bool:`
- `func is_burst() -> bool:`
- `func hip_only() -> bool:`
- `func held_rel_for(figure: String) -> Transform3D:`
- `func world_scale() -> float:`
- `func world_size(rotation_deg: Vector3 = Vector3.ZERO) -> Vector3:`

---

### `weapon_registry.gd`

`class_name WeaponRegistry` · 79 lines

`godot/scripts/systems/destruction/weapon_registry.gd`

> WeaponRegistry — Weapon definitions catalog (two-tier: res:// + user://). WEAPON_MASTER_PLAN Part 1 (D7). Line-for-line the BombRegistry pattern (which is itself line-for-line PropRegistry): user-tier weapons override res:// weapons on id collision, and a new weapons/*.json needs ZERO code changes to appear.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `RES_WEAPONS_DIR` = `"res://weapons"`
- `USER_WEAPONS_DIR` = `"user://weapons"`

**Public vars**
- `var registry: Dictionary = {}`
- `var load_errors: Array[String] = []`

**Public API**
- `func register(weapon_def) -> void:`
- `func get_weapon(p_id: String):`
- `func family(held_as: String) -> PackedStringArray:`
- `func count() -> int:`
- `func load_from_disk() -> void:`

---

### `dev_flag.gd`

`class_name DevFlag` · 253 lines

`godot/scripts/systems/dev_flag.gd`

> DevFlag — the ONE way a dev flag is read, and the registry of every flag (HERITAGE T3, 2026-11-11). A dev flag is a diagnostic switch: `INFILTRAITOR_<NAME>` in the environment on desktop, `<NAME>=<value>` in `dev_flags.cfg` on a handset (the `DevFlags` autoload loads that file at boot and hands it to `install()`). Resolution order, unchanged from DIAG-01: the environment, then the file, then the registry's default. WHY A STATIC CLASS NEXT TO THE AUTOLOAD. Half the reads were `OS.get_environment("INFILTRAITOR_*")` straight: static var initialisers, worker-thread code (the detonation plan), classes that are not nodes. None of those can reach `/root/DevFlags`, so a flag they read never reached an APK. `DevFlag` needs no scene tree: the overrides are a Dictionary written once on the main thread at boot and only read after, so a worker may call it (the Godot 4.6.1 / 4.7.2 worker race is about untyped operators, and every value here is typed). THE REGISTRY. `FLAGS` names every flag with its default and what it does. A name that is not in it is a loud `push_error`, at the read and for a `dev_flags.cfg` key at boot (a typo used to read "" in silence and a measurement quietly ran without its switch); `check_invariants.py` F1 fails a commit that reads a raw `INFILTRAITOR_` variable or a flag the registry does not hold, and one the registry holds that nothing reads. A default here is the value the flag has when it is set nowhere. A call site that passes its own fallback overrides it (`value("X", "fallback")`); new code should not, so the default lives in one place.

**Constants / tuning**
- `PREFIX` = `"INFILTRAITOR_"`
- `FLAGS` = `{ "AGENT_START_GU": ["", "\"x,y\": puts the agent's spawn (and so the camera's first centre) there without editing the map"], "AIM_DOME_LAYERS": ["ghost,shell,world", "the grenade aim dome's layers drawn, a cost ablation (`aim_dome_scenario.py`): any of ghost, shell (with the grid), world, comma-separated, or none"], "BENCHMARK": ["", "1: run the detonation benchmark (`_run_detonation_benchmark`) once the map is up, then quit"], "BENCH_GRENADE": ["0", "the benchmark's grenade index among the dev grenades"], "BENCH_RUNS": ["3", "how many detonations the benchmark times"], "BENCH_SETTLE_FRAMES": ["60", "frames the benchmark waits between runs"], "BLAST_MAX_RING": ["-1", "caps a bomb's blast rings (a smaller blast for a measurement); -1 = the bomb's own"], "BLAST_REPORT": ["", "1: print the blast's report in a release build (debug builds always print it)"], "BLAST_SEASON": ["1", "0: the blast without the per-material shot seasoning (RF-S rubble), an A/B"], "BOARD_STEP_MS": ["0", "holds the main thread this many ms after each phase of the 3D board's build (PB-2: a slow load watched step by step)"], "CAPTURE_PROFILE": ["", "the capture profile a take plays under, over the take's own (device_record.py --take uses `perf`)"], "CAPTURE_SHAPE": ["", "portrait / landscape: the shape a capture profile is applied in"], "CAPTURE_TIMING": ["", "1: a take records each frame's real duration to user://captures/<take>_timing.csv (capture.py --realtime)"], "CAPTURE_WINDOW_FIXED": ["", "1: the capture profile does not resize the window (capture.py sets the size itself)"], "CONE_REDRAW_ALWAYS": ["", "1: the tiles a guard sees (dev vision) redraw every frame, not only when they change (a cost A/B)"], "CONSEQUENCE": ["", "1: log the consequence beats of a blast (soot, then light) as they play"], "COSMETIC_DENSITY": ["", "decorative particle density per device (CosmeticDensity.parse); gameplay is never scaled"], "DEV_PANELS": ["", "1: show the dev hover label and the dev panels on the HUD"], "ENEMY_FAMILY": ["", "the guards' figure family (`ActorMesh3D.TRIPO_BY_FAMILY`), to compare looks"], "EVENT_FRAMES": ["", "1: report the worst frames of an event (a detonation, a shot): the device track's main instrument"], "FIRE_LIGHT": ["1", "0: a fire casts no light (an A/B of the fire light's cost)"], "FIRE_SURFACE": ["0.1", "the liquid fire's surface glow strength on the sheet"], "FLAME_EMBER_RATE": ["1.3", "the liquid flames' ember rate scale"], "FLAME_H": ["0.75", "the liquid flames' tongue height, GU"], "FLAME_STYLE": ["both", "the liquid flames: embers | tongues | both"], "FLAME_W": ["0.38", "the liquid flames' tongue width, GU"], "FLAT_LIGHT": ["", "1: every light bucket at one tone (a look diagnostic)"], "FLUID_AUTO_TICK": ["0", "seconds of real time per liquid turn (0 = only the game's turns)"], "FLUID_PREROLL": ["0", "liquid turns already run when the map opens (a capture)"], "FLUID_THREAD": ["1", "0: the liquid sheets step on the main thread, not a worker"], "FLUID_VALVE": ["", "\"seconds:body:source:rate;...\": turns a liquid source's valve at those real-time seconds"], "FRAME_PROBE": ["", "1: print per-frame timing lines (DIAG-01's frame probe)"], "FRAMING": ["", "portrait | landscape | desktop: forces the boot viewport framing"], "IDLE_WALL_POSE": ["", "a wall pose id (back, back_foot, back_pockets, side; the guard's armed variant follows its weapon): every guard with a wall at his side leans on it, in that pose, whenever he may (the WALL_LAB bench)"], "FREEZE_IDLE": ["", "1: idle clips, a pickup's bob and spin hold still (the light gate: a capture independent of how long a view change took)"], "FREEZE_GUARD_TURN": ["", "1: a guard snaps to its facing instead of easing (a capture of the cone)"], "GLASS_CRACK_CUT": ["", "0..1: how much of a crack's hole is cut from the pane (a look dial); default 1"], "GLASS_CRACK_OPACITY": ["", "the crack web's opacity (a Director look dial, moved twice)"], "GLASS_CRAZE_SHEET": ["", "forces one craze sheet for every crazed pane (photographing the family one at a time)"], "GLASS_CRAZE_TESTTILE": ["", "1: the crazes use the square wrap test tile"], "GLASS_CRAZE_TILE_VOXELS": ["", "the craze wrap tile's span in voxels"], "GLASS_DIAG": ["", "1: dump the glass slices / panes as numbers (a diagnostic of a rotated or sheared pane)"], "GLASS_DIM_SIDE": ["", "a glass voxel's side-face dimness against its main face (look calibration)"], "GLASS_DIM_TOP": ["", "a glass voxel's top-face dimness against its main face (look calibration); default 0.60"], "GLASS_OPENING": ["", "forces one opening shape of the family on every hit (photographed one at a time)"], "GLASS_RIM": ["", "the glass rim treatment A/B on a cut glass voxel"], "GLASS_RING_DIAG": ["", "1: log which blast ring breaks which glass voxel"], "GLASS_SHARD": ["", "forces one shard shape id for every shard (capture-only override)"], "GRADE": ["", "the board's colour grade parameters, \"a,b,c\" (BoardLook.grade_params)"], "GRENADE_GUS": ["", "\"x,y;x,y\": the cells the dev grenades are seeded at (dev captures)"], "GROUND_SCATTER": ["1", "0: no ground scatter (an A/B)"], "GROUND_SCATTER_X": ["1", "multiplies every zone's scatter density (handset measurement at several stamp counts)"], "GROUND_TRANSITIONS": ["1", "0: hard GU edges between grounds (an A/B of the feathered transitions)"], "GUARD_FACTIONS": ["", "\"a,b,...\": the factions dealt to the guards in order (a look comparison)"], "GUARD_REVEAL": ["1", "0: guards are not revealed by the reveal pass"], "HIDE_NODES": ["", "\"pattern,...\": hides every CanvasItem whose name matches (a cost ablation)"], "HIDE_NON_VOXEL": ["", "1: hides everything outside the voxel renderer (a cost ablation)"], "HIT_STOP": ["1", "0: no hit-stop on a bomb tagged hit_stop"], "HOLE_EQUIV": ["", "1: check the fast hole path against the reference one after a blast (an equivalence probe)"], "LAYOUT_RAIL": ["", "the rail id the layout overlay shows"], "LIGHT_BULK": ["1", "0: the light planes are written cell by cell, not in bulk (an A/B)"], "LIGHT_BULK_CHECK": ["", "1: compare the bulk light write with the cell-by-cell one"], "LIGHT_COOK_GATE": ["", "1: check the cooked light against a full repaint (costs a repaint)"], "LIGHT_EQUIV_PROBE": ["", "1: check the scoped light repaint's neighbourhood against a full one"], "LIGHT_SECONDS": ["", "the seconds the consequence light takes to settle (DIAG-19)"], "LIQUID_END_TURNS": ["0", "ends n turns where the agent stands, logging the statuses after each"], "LIQUID_FALLS": ["1", "0: no waterfall effects (an A/B of their cost; the flow is the plane's either way)"], "LIQUID_IGNITE": ["", "\"seconds:x,y,radius;...\" (inner GU): lights the flammable liquids at those real-time seconds"], "LIQUID_WALK": ["", "\"x,y;x,y;...\" (inner GU): walks the agent along that path once the map is up"], "LIQUID_WALK_FROM": ["", "\"x,y\" (inner GU): where LIQUID_WALK starts"], "MOVE_POINTS_PER_AP": ["", "cells one AP moves (default 3): a capture-only stretch for long straight runs (take agent_run_long)"], "MAP": ["", "the map to boot (capture-only: never rewrites the persisted choice)"], "MAX_FPS": ["", "caps the frame rate (0 = uncapped); measure the GPU uncapped"], "MEM_CENSUS": ["", "1: print the memory census once the map is loaded"], "MEM_STAGES": ["", "1: mark the memory stages from boot (MemStage)"], "NODE_CENSUS": ["", "1: print every node's class, canvas items and process state"], "NO_BURN": ["", "1: blasts set nothing alight (an ablation)"], "NO_CONSEQUENCE_LIGHT": ["", "1: the consequence light is not played (an instrument, never a look)"], "NO_LIGHT": ["", "1: the board's light is disabled (an ablation; the board is wrong on purpose)"], "NO_LIGHT_COOK": ["", "1: a committed blast does not cook its light change"], "NO_SOOT": ["", "1: the presenter paints no soot"], "NO_VSYNC": ["", "1: vsync off (a CPU-cost question only)"], "NO_WALK_CACHE": ["", "1: the walk cache warmer stays off (the control for its RAM cost)"], "OCC_DISABLE": ["", "1: no occlusion (a capture pair isolates the erased pixels)"], "OCC_LIVE_PROBE": ["", "1: log the live occlusion set against the store"], "OPENED_EDGES_CHECK": ["", "1: check the blast's fast opened-edge set against the slow one"], "PASS_SPLIT": ["1", "0: no depth-reading pass split, the transparent pass merges into the opaque one (the A/B control)"], "PICK_CHECK": ["0", "1: run the touch-picking check from every view after the map loads"], "PLAN_DIGEST": ["", "1: print a digest of each detonation plan (determinism checks)"], "PREDICTION_PROFILE": ["", "1: the prediction's per-phase profile and its worst frame"], "PROPS_MESH_DEMO": ["", "1: the static-props-as-meshes prototype (R3D-PROPS), no map data"], "PROP_DEBUG": ["", "1: log where each mesh prop is placed and how it breaks"], "PROP_SHATTER_DEMO": ["", "1: the prop shatter burst in isolation (R3D-PROPS)"], "RELEASE_VOXELS": ["1", "0: the containers keep their persistent Voxel objects (R3D-CLAIMS C2's A/B, ~990 B each)"], "RENDER3D_CHUNK": ["16", "the 3D board's chunk size in voxels per side"], "RENDER3D_LOAD_PARALLEL": ["1", "0: the board's chunk merge runs serially, not on the WorkerThreadPool (PB-6's A/B)"], "RENDER3D_VSCALE": ["1.0", "the board mesh's vertical scale: matched (158 / 156.8) or a float; 1.0 = true cubes (R3D-3)"], "RENDER3D_VSCALE_MARKER": ["0", "1: a bright one-storey box at a fixed cell, the reference for the vertical-scale look-call"], "RENDER_SCALE": ["", "the 3D render scale on a handset framing (default: the map's)"], "REPAINT_PROFILE": ["", "1: time each phase of a light repaint"], "RNG_SEED": ["", "the run's random seed (captures, device tables)"], "ROOF_FIRE": ["1", "0: fire does not spread across roofs"], "SCALE_3D": ["", "the 3D viewport scale (the canvas stays native)"], "SCALE_3D_MODE": ["fsr", "fsr | bilinear: how SCALE_3D upscales"], "SCENARIO": ["", "a scripted run: steps separated by ';' (ScenarioRunner)"], "SEED_GRENADES": ["0", "1: seed the dev grenades on load"], "SELECT_EQUIV": ["", "1: check the ranked voxel selection against the reference one"], "SELFTEST_DEVFLAG": ["", "dev_flags_selftest's own flag (it sets and reads it)"], "SELFTEST_DEVFLAG_NEVER_SET": ["", "never set: dev_flags_selftest's proof that an unset flag reads its fallback"], "SIGHT_FROM_EYES": ["", "1: what a guard detects follows his eyes at that moment, not the way he faces (a trial: the result of a step then depends on when it is taken)"], "SHOT_AGENT_CELL": ["", "\"x,y\": puts the agent there before a scripted shot"], "SHOT_GUARD_CELL": ["", "\"x,y\": puts the target guard there before a scripted shot"], "SHOT_SCOPE_PROBE": ["", "1: check a scoped repaint after a shot against a full one"], "SHOT_SETTLE_FRAMES": ["30", "frames a scripted shot waits for its impact to settle"], "SHOT_WEAPON": ["", "the weapon a scripted shot fires"], "SKIP_JUNCTIONS": ["", "1: junction columns are left out of the walk (a 2D-era capture instrument)"], "SMOKE_ALPHA_GAIN": ["2.4", "the blast smoke's alpha gain (read once at class load)"], "SMOKE_CHANCE": ["", "a global smoke chance over every material row; < 0 or unset = the rows'"], "SMOKE_FEATHER": ["", "the smoke field's edge feather (default 0.75)"], "SMOKE_SCALE": ["1.7", "the blast smoke's base scale (read once at class load)"], "SOFT_REST": ["1", "0: soft sheets are not settled at load"], "SOFT_REST_CACHE": ["1", "0: soft sheets settle without the rest cache"], "SOFT_SHEET_RELEASE": ["1", "0: a blast does not release the soft roofs (the cloth stays up)"], "SOFT_SHEET_THREAD": ["1", "0: soft sheets simulate on the main thread"], "SOFT_WALLS": ["1", "0: cloth / cardboard walls are not sheets"], "SOOT_SMOOTH": ["1", "0: a floor top reads one cell's soot instead of blending its four nearest (an R3D-LOOK handset A/B)"], "STRETCH_VIEWPORT": ["", "1: the window's content scale mode is VIEWPORT (a cost A/B)"], "STRUCT_CASCADE_S": ["0.04", "seconds between the steps of a structural fall"], "STRUCT_CUT": ["", "\"x,y,level,...\": the cells the struct_cut scenario cuts"], "STRUCT_GRAVITY": ["1", "0: what loses its support does not fall (RF-G)"], "STRUCT_GRAVITY_SCALE": ["1.0", "the structural fall's gravity scale"], "STRUCT_UNIVERSAL": ["1", "0: only the legacy support rule decides what falls"], "SURFACE_PATCH_DEMO": ["", "1: the one-leaf-patch decal prototype (R3D-SURFACES), no map data"], "TELEMETRY": ["", "1: telemetry on"], "TEL_CHANNELS": ["", "\"a,b,...\": the telemetry channels to record"], "TEL_FILE": ["1", "0: telemetry is not written to its file"], "TEL_LOGCAT": ["1", "0: telemetry is not echoed to the log"], "THROW_PROFILE": ["", "1: the throw's timeline (DIAG-22)"], "TIME_SCALE": ["", "the engine's time scale (0.25 = a quarter speed): a slow-motion take that keeps every in-between frame (Movie Maker still writes 60 fps)"], "TRIPO_FIGURE": ["male", "the Agent the agent wears: male | female"], "TRIPO_MOVE": ["walk", "the clip the Tripo figure moves with"], "VENT_STEAM": ["1", "0: no steam plumes from the vents (a handset A/B)"], "VENT_STEAM_KIND": ["", "every vent takes this kind (steam, steam_big)"], "VENT_STEAM_RATE": ["1", "> 1 spaces the puffs out (fewer live puffs)"], "VENT_STEAM_SIZE": ["1", "multiplies the steam puffs' size"], "VFX_DRAW_NOOP": ["", "1: the VFX draw calls do nothing (an ablation)"], "VFX_DRAW_PROBE": ["", "1: count the VFX draw calls"], "WALK_EQUIV": ["", "1: check the fast map walk against the reference one"], "WATER_RAIN": ["", "forces the liquid rain kind (a look study)"], "WATER_STUDY": ["", "forces the liquid look kind (a look study)"], "ZOOM": ["", "the camera zoom (a capture or a cost measurement)"], }`
- `REGISTRY_DEFAULT` = `"\u0001registry"`

---

### `dev_flags.gd`

extends `Node` · 217 lines

`godot/scripts/systems/dev_flags.gd`

> DevFlags — the one seam every diagnostic switch is asked through. DIAG-01. Autoload singleton, registered as `DevFlags`. WHY THIS EXISTS The project's diagnostic surface is ~200 `OS.get_environment("INFILTRAITOR_*")` reads. That works perfectly on desktop and is **completely inert inside an APK**: environment variables do not reach an Android application. So on the one platform the game actually ships to, `INFILTRAITOR_EVENT_FRAMES` — the instrument that reports the worst frame of a detonation, which is the number the whole device track exists to obtain — could not be turned on at all, and the build on the phone was a black box. RESOLUTION ORDER, and why it is this order: 1. `OS.get_environment("INFILTRAITOR_<name>")` 2. the overrides file (see below) 3. the caller's default The environment comes FIRST so that desktop behaviour is bit-identical to what it was before this file existed. Every capture harness, every `INFILTRAITOR_X=1 godot ...` invocation in the docs, and every selftest keeps working unchanged, and a stale flags file on a dev machine can never quietly override what a developer typed on the command line. THE OVERRIDES FILE — `/sdcard/Android/data/<package>/files/dev_flags.cfg` Measured 2026-09-12 on a Moto G04s, against the three alternatives: - An intent extra (`am start --esa command_line_args …`) is **accepted by Android and never reaches Godot** — `InitEngine with params:` came back byte-identical and `--verbose` produced no extra output. Dead end. - `adb push` to `user://` needs a **debuggable** build, and a debug template is not a release template — it would change the very performance being measured. - `command_line/extra_args` in the export preset works, but is baked at export time: ~40 s per flag change. The app's own EXTERNAL files directory has none of those problems. Android 11+ grants every app free access to it, `adb push` writes there in milliseconds with no declared permission, and the APK being measured stays the APK that ships. That is the whole reason this class reads a file at all. FORMAT — one `KEY=VALUE` per line, `#` comments and blank lines ignored. The KEY is the flag name WITHOUT the `INFILTRAITOR_` prefix: # measure one detonation EVENT_FRAMES=1 MAP=PLAYGROUND ⚠️ THE FILE IS READ ONCE, AT BOOT. Pushing a new one mid-run changes nothing until the next launch — deliberate, so a flag cannot change underneath a measurement that is already running.

**Constants / tuning**
- `FLAG_PREFIX` = `"INFILTRAITOR_"`
- `FLAGS_BASENAME` = `"dev_flags.cfg"`

**Public API**
- `func on(flag_name: String) -> bool:`
- `func value(flag_name: String, fallback: String = "") -> String:`
- `func num(flag_name: String, fallback: int = 0) -> int:`
- `func real(flag_name: String, fallback: float = 0.0) -> float:`
- `func source_path() -> String:`
- `func overrides() -> Dictionary:`
- `func external_files_dir() -> String:`

---

### `earth_variant_selector.gd`

`class_name EarthVariantSelector` · 29 lines

`godot/scripts/systems/earth_variant_selector.gd`

> EarthVariantSelector — DESTRUCTION_MASTER_PLAN D2/D4 core. Floor/slab voxels don't have corners or continuous facade planes to project (unlike walls) — they were a small pre-authored palette of voxel atoms, scattered across the grid by a deterministic hash of position. This is the whole mechanism: no shear, no junction compositor, no per-map baking step. R3D-END cleanup (2026-09-26): the eight atoms this indexed (`voxel_earth_0..7.png`) were archived to ARCHIVE/voxel_atoms_2d/ — the 3D board has no atom. The selector stays as the deterministic-variant reference (B4) for R3D-LOOK, which decides what a variant is on a 3D face. Determinism is the entire point (D5): hash(x, y, level) is recomputed identically forever, never stored. A voxel's look never changes just because a neighbour got destroyed and exposed it — there is nothing to "pop" because nothing was ever assigned; it's re-derived the same way every time it's looked at.

**Constants / tuning**
- `VARIANT_COUNT` = `8`

---

### `enemy_phase_controller.gd`

`class_name EnemyPhaseController` · extends `Node` · 196 lines

`godot/scripts/systems/enemy_phase_controller.gd`

**Public vars**
- `var shoot: Callable = Callable()`

**Public API**
- `func run_single_guard_turn( guard, player_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i, occupied: Dictionary, tic_callback: Callable,   ## room._apply_tic_result noise_callback: Callable,  ## M2-14: room._on_guard_emits_noise (guard noise emission) ## G3 STAGE D — the set the guard's FEET obey, which since G-D8 is not the ## one its eyes do. Empty means "same as `blocked_edges`", so every caller ## that has not been split behaves exactly as it did. movement_edges: Dictionary = {} ) -> Dictionary:`
- `func run_guards_together( guards: Array, in_combat: Callable, player_cell: Vector2i, blocked_cells: Dictionary, blocked_edges: Dictionary, room_size: Vector2i, occupied: Dictionary, tic_callback: Callable, noise_callback: Callable, movement_edges: Dictionary = {} ) -> void:`
- `func build_blocked_edge_set(edges: Array[Dictionary]) -> Dictionary:`
- `func build_movement_edge_set(edges: Array[Dictionary], glass_edges: Dictionary, edge_registry) -> Dictionary:`

---

### `facade_sampler.gd`

`class_name FacadeSampler` · 33 lines

`godot/scripts/systems/facade_sampler.gd`

> FacadeSampler — the FNV-1a hash every deterministic pick in the game reads (B4) It began as the 2D bake's sampler of the infinite facade plane (mirrored-repeat addressing) and its per-run window origins. Both went with the 2D board (R3D-END; last present in `6bb89cb4`, and the window origins are R3D-LOOK's reference). What is left is the hash, kept in this file because the B4 hook pins its constants here.

---

### `fluid_container.gd`

`class_name FluidContainer` · extends `RefCounted` · 213 lines

`godot/scripts/systems/fluid_container.gd`

> FluidContainer — a body of liquid takes the shape of WHAT HOLDS IT (Director, 2026-10-19: "o corpo liquido precisa se espalhar pelo recipiente, ao inves de ter uma dimensao pre-definida"; "tome as melhores decisoes com o objetivo de fazer o liquido funcionar por construcao e nao por definicao"). A map no longer types a rectangle, walls, roofs, a bore's floor or grates: it names the liquid, a SEED (a point in the pool, or where a pipe pours) and how high the liquid may stand (`brim`, voxels over the floor top, default 0: the floor's edge, i.e. a pit holds up to its rim). Everything else is READ from the voxels: - A voxel COLUMN's floor `F` is the top of the lowest run of solid voxels in it (a pit's bed, the floor slab, a pipe's lower shell); its `ceiling` is the first solid over the air above `F` (a pipe's roof), if any within `CEILING_REACH` levels. - The body is a FLOOD over columns from the seed: a column joins when its floor is under the brim (the pool fills the pit, wall to wall) or when it lies strictly DOWNHILL of a column already in (water runs down a chute, a pipe's bore onto the channel), or LEVEL with it under a roof (along a bore), and always only where the two columns' AIR meets (water on one floor fits under the other's roof: a thin pipe shell keeps the bore apart from the floor under the pipe's belly, though the columns touch). A pit wall, a curb, a divider, a pipe's shell are simply columns whose floor stands too high: nothing types them. - The flood's columns are gathered into the plane's cells (`cell` GU, 4 x 4 columns at 0.5): a cell is in the body when any of its columns is; its ground is the lowest of their floors, its ceiling the lowest of their roofs; a cell whose columns are partly blocked BETWEEN open ones (a grating's bars) lets a liquid through by its fluidity (`FluidPlane.GRATE_*`), as the old typed grates did. Cells outside the body are walls: a body never spills (17/10 ruling). The plane it builds is an ordinary `FluidPlane` (ground and depth over the body's lowest floor `base`, `dig` = how far that lies under the floor top); the sheet, the falls and the rules draw and read it as before. When the world changes (a blast, an acid, a fall), `refresh` re-reads the columns of the touched cells, so a curb that goes lets the water in by construction. PURE: the world is a Callable(x, y, level) -> bool (solid), so a selftest builds one.

**Constants / tuning**
- `FluidPlaneRef` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `CEILING_REACH` = `24`
- `MAX_COLUMNS` = `65536`
- `NONE` = `-1073741824`

**Public vars**
- `var solid: Callable`
- `var low_level: int = 0`
- `var high_level: int = 0`
- `var per_gu: int = 8`
- `var leaked: bool = false`
- `var max_columns: int = MAX_COLUMNS`
- `var region: Dictionary = {}`

**Public API**
- `func setup(solid_at: Callable, lowest: int, highest: int, columns_per_gu: int = 8) -> void:`
- `func floor_of(col: Vector2i) -> int:`
- `func ceiling_of(col: Vector2i) -> int:`
- `func flood(seed_col: Vector2i, brim_level: int) -> void:`
- `func build_plane(cell_gu: float, fluidity: float, brim_level: int, info: Dictionary) -> RefCounted:`
- `func refresh(plane: RefCounted, columns: Array, brim_level: int, info: Dictionary) -> int:`

---

### `fluid_plane.gd`

`class_name FluidPlane` · extends `RefCounted` · 521 lines

`godot/scripts/systems/fluid_plane.gd`

> FluidPlane — the gameplay TRUTH of a body of liquid: a grid of cells, each with a ground height and a depth, advanced a fixed number of rounds per TIC (a turn). M6 F1 (`MATERIALS_MASTER_PLAN` §6). PURE: no node, no store, no randomness; the same inputs give the same depths, so a prediction can replay it (`PREDICTION_MASTER_PLAN`) and a selftest can pin it. It is a height-field with MOMENTUM ("virtual pipes", Mei et al. 2007): each cell keeps four outflows (to +x, -x, +y, -y) that carry over from round to round, accelerate with the difference in surface height `H = ground + depth` and are damped by friction; a cell never gives away more than it holds. A wave therefore TRAVELS (a channel fills from its source toward its drain over several turns) instead of the slow diffusion of a plain equalising rule. `fluidity` (0..1, a liquid's `gameplay.fluidity`) is the whole difference between water and tar: it sets the acceleration and the friction, and below `GRATE_MIN_FLUIDITY` a GRATE blocks the liquid (the thin ones pass). UNITS. Depth and ground are in VOXELS of height (1 voxel = 1/8 GU; a curb two voxels high is `ground = 2`). A cell is `cell_gu` GU wide (0.25 = two voxels, so a curb rail is exactly one cell). A cell with `ground >= WALL` is solid: nothing enters it. The OUTER ring of the grid is the rim of the body: its cells have a ground (a curb), hold depth only above it, and anything they hold SPILLS out of the body every round (`spilled`), so a body whose level reaches its rim overflows instead of rising forever. It never writes the `VoxelStore` (rule 8) and a level is data the caller derives (rule 9).

**Constants / tuning**
- `WALL` = `1000.0`
- `LEGACY_WALL` = `8.0`
- `ROUNDS_PER_TICK` = `24`
- `GRATE_MIN_FLUIDITY` = `0.2`
- `GRATE_FULL_FLUIDITY` = `0.8`
- `MAX_CELLS` = `4096`
- `MIN_CELL_GU` = `0.125`
- `WEIR_C` = `0.035`
- `FALL_DROP` = `2.0`
- `FALL_MIN_FLOW` = `0.002`

**Public vars**
- `var cols: int = 0`
- `var rows: int = 0`
- `var cell_gu: float = 0.25`
- `var origin: Vector2 = Vector2.ZERO`
- `var fluidity: float = 1.0`
- `var ground: PackedFloat32Array = PackedFloat32Array()`
- `var depth: PackedFloat32Array = PackedFloat32Array()`
- `var ceiling: PackedFloat32Array = PackedFloat32Array()`
- `var spilled: float = 0.0`
- `var committed: PackedFloat32Array = PackedFloat32Array()`
- `var dig: float = 0.0`
- `var surface_cap: float = 1.0e9`
- `var threaded: bool = false`
- `var rounds_scale: float = 1.0`

**Public API**
- `func setup(width: int, height: int, cell_size_gu: float, grid_origin: Vector2, liquid_fluidity: float) -> void:`
- `func index(c: int, r: int) -> int:`
- `func in_grid(c: int, r: int) -> bool:`
- `func is_rim(c: int, r: int) -> bool:`
- `func cell_of(gu: Vector2) -> Vector2i:`
- `func cells_in(rect: Rect2) -> PackedInt32Array:`
- `func set_ground_rect(rect: Rect2, height: float) -> void:`
- `func set_ceiling_rect(rect: Rect2, height: float) -> void:`
- `func add_source(rect: Rect2, rate: float) -> void:`
- `func set_source_rate(index: int, rate: float) -> bool:`
- `func source_rate(index: int) -> float:`
- `func lower_ground(rect: Rect2, height: float) -> void:`
- `func add_sink(rect: Rect2, rate: float) -> void:`
- `func add_grate(axis: String, at: float) -> void:`
- `func open_grate(axis: String, at: float) -> void:`
- `func add_inputs(fluid: Dictionary) -> void:`
- `func surface(i: int) -> float:`
- `func falls() -> Array:`
- `func total_volume() -> float:`
- `func tick() -> void:`
- `func begin_tick() -> void:`
- `func step_rounds(count: int) -> void:`
- `func consume(i: int, amount: float) -> void:`
- `func has_pending() -> bool:`
- `func finish_tick() -> void:`
- `func rounds_per_tick() -> int:`
- `func mark_ground_changed() -> void:`
- `func set_cell_pass(i: int, fraction: float) -> void:`

---

### `frame_rate.gd`

`class_name FrameRate` · extends `RefCounted` · 50 lines

`godot/scripts/systems/frame_rate.gd`

> FrameRate — the player's frame-rate cap (Director, 2026-10-08). The default is 30 fps on every platform: the ratified target (`DEVICE_DIAGNOSTICS` §0.5), and on the floor device (Moto g04s) 30 and 60 are the same run, because a frame costs ~23 ms of GPU and vsync already holds it at 30. On a faster phone or a desktop the cap saves power and heat. A player with better hardware may choose 60 or no cap (0); the choice is kept in `user://settings.cfg` (the file `LocalizationManager` already writes), section `display`, key `max_fps`. ⚠️ NO CHOICE UNDER 30. Measured 2026-10-08 (`PERFORMANCE_BUDGET_MASTER_PLAN` §0c): below 30 the cost per frame does not fall and the blast's effects, which age in drawn frames, stretch in wall time (6.9 s -> 9.3 s at 15 fps). `MAX_FPS=<n>` (DevFlags) still overrides this for a measurement (`Room._apply_perf_ablations()`).

**Constants / tuning**
- `CHOICES` = `[30, 60, 0]`
- `DEFAULT_CAP` = `30`
- `SETTINGS_PATH` = `"user://settings.cfg"`
- `SETTINGS_SECTION` = `"display"`
- `SETTINGS_KEY` = `"max_fps"`

---

### `frame_split.gd`

`class_name FrameSplit` · extends `RefCounted` · 45 lines

`godot/scripts/systems/frame_split.gd`

> FrameSplit — per-subsystem CPU attribution for the frame probe. PERF-DEV (2026-09-12). On the Moto g04s the idle frame was measured process-bound: `Performance.TIME_PROCESS` held ~42 ms while render gpu read 19 ms. That monitor is a MAXIMUM retained over roughly a second, not a mean (it read 246 ms inside a span whose frame mean was 92 ms), and it says nothing about WHERE the main thread goes. Each device cycle costs minutes, so ablating one subsystem per build is the slow way to find it; this names the share of each instrumented call site in a single run. Armed by `Room` from `FRAME_PROBE`. Call sites guard their own clock read with `FrameSplit.enabled`, so a disarmed build pays one static bool per site. ⚠️ The shares do not add up to the frame. Anything not wrapped is not counted, and `_draw()` callbacks run during the deferred flush, not inside the `_process` that queued them — read each label as a floor on that subsystem, never the remainder as "the engine".

---

### `gfx_census.gd`

`class_name GfxCensus` · extends `RefCounted` · 359 lines

`godot/scripts/systems/gfx_census.gd`

> GfxCensus — PERFORMANCE_BUDGET PB-2: WHO owns the graphics memory. The Galaxy A16 reads ~590 MiB of `Graphics` PSS after a PLAYGROUND load and Android's release build has no engine counter for it (`RenderingServer.get_rendering_info` reads 0 there). This walks what the scene actually HOLDS on the GPU side and sizes it from the CPU-side description: every texture a material, a mesh or a canvas item points at (deduplicated by RID, sized with `Image.get_data_size()` so the format and the mipmaps are counted), every mesh's vertex / index arrays, every MultiMesh's instance buffer, and the viewports' render targets. Each item lands in a CATEGORY (asset folder or owning node), so the answer is a table, not a total. ⚠️ AN ESTIMATE OF THE CONTENT, NOT A DRIVER READ. The driver adds padding, its own copies, the shader cache and the render targets' intermediate buffers; compare the sum with the engine counters printed beside it (desktop) and with the handset's `GL mtrack` total, and treat the gap as "engine/driver", never as zero. Called from the scenario op `gfx_census <name>`. Diagnostic only: it reads images back from the GPU (slow), never in play.

**Constants / tuning**
- `MIB` = `1024.0 * 1024.0`

---

### `glass_materials.gd`

`class_name GlassMaterials` · 225 lines

`godot/scripts/systems/glass_materials.gd`

> GlassMaterials — GLASS_MASTER_PLAN G-D16, the glass FAMILY seam. WHY THIS EXISTS, and it is measured rather than stylistic. Before G-VARIANT, "is this glass?" was written as a bare `material == "glass"` in TWENTY-FIVE places across rendering, geometry, occlusion, the guard phase, the shot path and the cook. Every one of them is a BEHAVIOUR: a glass slice does not occlude, does not enter the vision edge set, groups into a pane, lets a round through, renders on its own transparent layers, drops no smoke, and anchors no shards. G-D16 adds `glass_armored` and `glass_screen_{green,red,amber}` as members of that same family — *"a family of tinted behaviour classes, not new geometry"*. Adding them against 25 literal comparisons would make each new material a silently OPAQUE wall that happens to be named glass: it would occlude, block sight, stop rounds, puff smoke, and never form a pane. Nothing would error. So the family is asked, never compared. `is_glass()` is the only question the engine is allowed to ask about glass-ness, and `check_invariants.py` rule **L2** fails any new bare comparison outside this file. ── WHAT THIS FILE IS NOT ── It is not a second material registry. Resistance, destroy/dent/crack factors and `base_color` stay where they already live — `ASSETS/materials/<id>/<id>.json` via `MaterialResistanceTable`/`MaterialRegistry`, and `ShotPunchTable`'s balance rows. This file answers exactly one thing: which material ids are in the glass family, and (from V-C) which behaviour class each one carries.

**Constants / tuning**
- `FAMILY` = `["glass", "glass_armored", "glass_screen_green", "glass_screen_red", "glass_screen_amber"]`
- `BASE` = `"glass"`
- `FRACTURE_WIDTHS` = `["tight", "wide"]`
- `CLASS_OF` = `{ "glass": Class.BREAKABLE, "glass_armored": Class.ARMORED, "glass_screen_green": Class.INDESTRUCTIBLE, "glass_screen_red": Class.INDESTRUCTIBLE, "glass_screen_amber": Class.INDESTRUCTIBLE, }`
- `CLASS_UNSET` = `-1`
- `CLASS_NAMES` = `{ "breakable": Class.BREAKABLE, "armored": Class.ARMORED, "indestructible": Class.INDESTRUCTIBLE, }`

---

### `grenade_roll.gd`

extends `RefCounted` · 154 lines

`godot/scripts/systems/grenade_roll.gd`

> GrenadeRoll: the way of a grenade bowled low (MOVEMENT §11.6 step 7; Director, 2026-11-12: *"Lance baixo e rola"*): out of a low hand, down short of the target, and rolling the rest. What it runs over sends it a little aside, on or back, now barely and now a lot (Director, 2026-12-29: *"como um 'morrinho artilheiro' do futebol, que pode afastar, repelir, ou mesmo aproximar mais a granada do alvo, com intensidades variantes"*), and a wall gives it back. Without `rng` it is the throw as it was meant, which ends on the target: what the aim shows. Pure, on the floor in GU with the middle of a cell at its whole numbers, heights in GU. Worked out whole as it leaves the hand, so where it goes off is known before it is there. No `class_name`: preload it.

**Constants / tuning**
- `STEP_S` = `1.0 / 120.0`
- `GRAVITY` = `9.0`
- `UP` = `0.25`
- `FRICTION` = `5.0`
- `TOUCH_KEEPS` = `0.85`
- `HOP_KEEPS` = `0.35`
- `HOP_LEAST` = `0.12`
- `WALL_KEEPS` = `0.45`
- `BUMP_EVERY` = `Vector2(0.45, 1.2)`
- `BUMP_TURN_DEG` = `Vector2(1.0, 13.0)`
- `BUMP_SPEED` = `0.16`
- `TURN_MOST_DEG` = `15.0`
- `SPEED_MOST` = `0.12`
- `BUMP_HOP` = `Vector2(0.008, 0.09)`
- `MOST_S` = `6.0`
- `CORNER` = `0.06`

---

### `image_source.gd`

`class_name ImageSource` · 38 lines

`godot/scripts/systems/image_source.gd`

> ImageSource — the one way runtime code reads a PNG as pixels. Two sources, chosen per path: - The raw file, when it is on disk: editor runs and `--script` CLI runs (selftests, bakes). CLI-baked PNGs have never been through the editor's import scan, so `load()` fails with "No loader found" for them. - The imported resource, when the raw file is NOT on disk: every exported build (web, Android). An export ships only the imported `.ctex`, never the source PNG, so a raw `Image.load()` fails there — grey walls with no facade, an invisible grenade, silently. Every PNG in this project imports with `compress/mode=0` (lossless), so the imported pixels equal the source pixels — B2 (grayscale) and B3 (alpha from canon) hold on both paths.

---

### `json_file.gd`

`class_name JsonFile` · 64 lines

`godot/scripts/systems/json_file.gd`

> JsonFile — the one way a catalogue reads a JSON row from disk, loudly (B6). AUDIT 2026-10-07: the five catalogues (`MaterialRegistry`, `MaterialResistanceTable`, `PropRegistry` props and slots, `BombRegistry`, `WeaponRegistry`) dropped a row that did not parse or had no `id` without saying which file: Godot's own `Parse JSON failed. Error at line 0` names no path, and an id-less row said nothing at all. A typo in `bombs/frag_grenade.json` made the grenade vanish; a broken material row fell to the generic look, silently wrong. Every failure here is `push_error`'d WITH the path and appended to the caller's `errors`, so a selftest (`registry_load_errors_selftest`) and a future mod validator can read it. The same goes for the vector fields a row carries: `[1.0]` where three numbers are expected used to abort `from_json()` half-way with a SCRIPT ERROR (the rest of the row unread); `vector3()` / `vector2i()` fall back to the default and say so.

---

### `exposure_system.gd`

`class_name ExposureSystem` · extends `Node` · 478 lines

`godot/scripts/systems/lighting/exposure_system.gd`

> ExposureSystem — Tactical Exposure & Stealth Semantics Responsibility: Convert shadow topology into discrete visibility classes for tactical stealth queries and gameplay semantics. This system: - Does NOT render or project shadows - Does NOT control AI perception (yet) - Does interpret lighting topology as stealth risk The exposure grid maps each tile to a semantic visibility class that gameplay and AI can query to make stealth decisions.

**Constants / tuning**
- `FULL_LIT` = `5`
- `DIM` = `4`
- `PENUMBRA` = `3`
- `SHADOW` = `2`
- `DEEP_SHADOW` = `1`
- `OCCLUDED_VOID` = `0`
- `CLASS_NAMES` = `{ FULL_LIT: "FULL_LIT", DIM: "DIM", PENUMBRA: "PENUMBRA", SHADOW: "SHADOW", DEEP_SHADOW: "DEEP_SHADOW", OCCLUDED_VOID: "OCCLUDED_VOID", }`
- `STABILITY_STATIC` = `"static"`
- `STABILITY_TEMPORAL` = `"temporal"`
- `STABILITY_DYNAMIC` = `"dynamic"`
- `STABILITY_OCCLUDED` = `"occluded"`
- `DETECTION_MULT` = `{ FULL_LIT:      1.00,    # Agent fully visible (100% base chance) DIM:           0.80,    # Dimly lit (80% base chance) PENUMBRA:      0.55,    # Edge of shadow (55% base chance) SHADOW:        0.30,    # Concealed in shadow (30% base chance) DEEP_SHADOW:   0.10,    # Hidden in deep shadow (10% base chance) OCCLUDED_VOID: 0.01,    # Extreme stealth (1% base chance, elite only) }`

**Public vars**
- `var blocked_cells: Dictionary = {}`
- `var blocked_edges: Dictionary = {}`
- `var confidence_static: float = 0.90`
- `var confidence_dynamic: float = 0.50`
- `var confidence_temporal: float = 0.25`
- `var confidence_occluded: float = 1.00`

**Public API**
- `func set_room_size(size: Vector2i) -> void:`
- `func set_structural_data(cells: Dictionary, edges: Dictionary) -> void:`
- `func rebuild_from_results(results: Array) -> void:`
- `func get_cells_by_exposure(level: int) -> Array[Vector2i]:`
- `func get_shadow_cells() -> Array[Vector2i]:`
- `func get_penumbra_cells() -> Array[Vector2i]:`
- `func get_visibility_class(cell: Vector2i) -> int:`
- `func get_exposure_label(cell: Vector2i) -> String:`
- `func get_tiles_by_class(target_class: int) -> Array:`
- `func get_exposure_stats() -> Dictionary:`
- `func get_detection_multiplier(cell: Vector2i) -> float:`
- `func get_tile_risk(cell: Vector2i) -> float:`
- `func get_tile_debug_info(cell: Vector2i) -> String:`
- `func get_shadow_depth(cell: Vector2i) -> int:`
- `func get_exposure_confidence(cell: Vector2i) -> float:`
- `func get_shadow_stability(cell: Vector2i) -> String:`
- `func get_structurally_hidden_tiles() -> Array:`
- `func clear() -> void:`

---

### `light_anchor.gd`

`class_name LightAnchor` · extends `RefCounted` · 101 lines

`godot/scripts/systems/lighting/light_anchor.gd`

> LightAnchor — Semantic light placement socket Represents a natural attachment point for light sources. Decouples light placement from visual art. Anchors serve as "sockets" where level design specifies valid light positions. Examples: ceiling mount, wall sconce, floor uplighter, column spotlight.

**Constants / tuning**
- `TYPE_CEILING` = `"ceiling"`
- `TYPE_WALL` = `"wall"`
- `TYPE_FLOOR` = `"floor"`
- `TYPE_COLUMN` = `"column"`
- `TYPE_SPOTLIGHT` = `"spotlight"`
- `TYPE_AMBIENT` = `"ambient"`

**Public vars**
- `var anchor_cell: Vector2i = Vector2i.ZERO`
- `var anchor_type: String = TYPE_CEILING`
- `var anchor_height: int = 0`
- `var emission_direction: Vector2i = Vector2i.DOWN`
- `var light_radius: int = 4`
- `var light_intensity: float = 1.0`
- `var light_color: Color = Color.WHITE`
- `var authored: bool = true`
- `var locked: bool = false`
- `var description: String = ""`

**Public API**
- `func is_valid() -> bool:`
- `func debug_info() -> String:`

---

### `light_registry.gd`

`class_name LightRegistry` · extends `Node` · 103 lines

`godot/scripts/systems/lighting/light_registry.gd`

> LightRegistry — Centralized light source management Responsibilities: ✓ Register/unregister lights ✓ Query lights by position/properties ✓ Track ownership and state Does NOT: ✗ Render lights ✗ Calculate shadows ✗ Compute exposure ✗ Manage visual effects Pure data storage and queries for the lighting system.

**Public API**
- `func register_light(light) -> void:`
- `func remove_light(light_id: String) -> void:`
- `func get_all_lights() -> Array:`
- `func get_active_lights() -> Array:`
- `func is_empty() -> bool:`
- `func update_temporal_all(delta: float) -> Array:`
- `func clear_all() -> void:`

---

### `light_source.gd`

`class_name LightSource` · extends `RefCounted` · 249 lines

`godot/scripts/systems/lighting/light_source.gd`

> LightSource — Explicit light entity with semantic ownership Foundation for tactical lighting system. Defines: - Spatial properties (position, height, radius) - Type semantics (omni, directional, cone, ambient) - Energy levels (tactical, visual) - Direction for directional/cone types Does NOT define: - shadow projection - exposure calculation - color/visual appearance - runtime animation

**Constants / tuning**
- `TYPE_OMNI` = `"omni"`
- `TYPE_AMBIENT` = `"ambient"`
- `HEIGHT_FLOOR` = `0`
- `HEIGHT_LOW_COVER` = `1`
- `HEIGHT_HUMAN` = `2`
- `HEIGHT_TALL_STRUCTURE` = `3`
- `HEIGHT_OVERHEAD` = `4`
- `TINT_WARM` = `0`
- `TINT_COOL` = `1`
- `FLICKER_ON_HOLD_MIN` = `2.0`
- `FLICKER_ON_HOLD_MAX` = `6.0`
- `FLICKER_BLIPS_MIN` = `1`
- `FLICKER_BLIPS_MAX` = `4`
- `FLICKER_BLIP_OFF_MIN` = `0.03`
- `FLICKER_BLIP_OFF_MAX` = `0.16`
- `FLICKER_BLIP_ON_MIN` = `0.04`
- `FLICKER_BLIP_ON_MAX` = `0.22`
- `FLICKER_DIM_ENERGY` = `0.18`
- `FLICKER_DIM_CHANCE` = `0.35`
- `STATE_ON` = `"on"`
- `STATE_FLICKER` = `"flicker"`
- `STATE_PULSE` = `"pulse"`

**Public vars**
- `var cell: Vector2i = Vector2i.ZERO`
- `var height_class: int = HEIGHT_OVERHEAD`
- `var light_type: String = TYPE_OMNI`
- `var radius: int = 5`
- `var active: bool = true`
- `var direction_angle: float = 0.0`
- `var cone_angle: float = 90.0`
- `var tactical_energy: float = 1.0`
- `var visual_energy: float = 1.0`
- `var warmth: float = 0.0`
- `var tint: int = 0`
- `var reach: float = 1.0e9`
- `var fading: bool = false`
- `var inner_ratio: float = -1.0`
- `var flicker_enabled: bool = false`
- `var flicker_interval: float = 1.0`
- `var flicker_phase: float = 0.0`
- `var pulse_enabled: bool = false`
- `var pulse_speed: float = 1.0`
- `var pulse_phase: float = 0.0`
- `var pulse_min: float = 0.5`
- `var pulse_max: float = 1.0`
- `var rotation_speed: float = 0.0`
- `var rotation_phase: float = 0.0`
- `var current_state: String = STATE_ON`
- `var energy_multiplier: float = 1.0`
- `var changed_this_frame: bool = false`
- `var last_energy: float = 1.0`
- `var light_id: String = ""`
- `var owner_name: String = ""`

**Public API**
- `func update_temporal_state(delta: float) -> void:`
- `func set_flicker(enabled: bool, interval: float = 1.0) -> void:`
- `func get_effective_tactical_energy() -> float:`
- `func get_direction_vector() -> Vector2:`

---

### `shadow_projector.gd`

`class_name ShadowProjector` · extends `Node` · 252 lines

`godot/scripts/systems/lighting/shadow_projector.gd`

> ShadowProjector — Geometric (tiered + penumbra) floor-shadow projection For each light, classifies reachable cells (clear LOS within radius) as fully_lit / dim, then casts a *geometric* shadow from each occluding object: the shadow falls in the grid direction away from the light, with a length derived from object-height tier × light-height factor × a mild distance stretch (deterministic, not random). The shadow tip softens to penumbra. Slice 1 (VIS-01): object shadows from blocked_cells. Wall-edge floor shadows and multi-tile silhouette width are future work. Does NOT: - blend shadows from multiple lights (ExposureSystem max-merges per cell) - cache results (caller manages ShadowResult lifetime) - render visualization (that's ShadowOverlay's job)

**Constants / tuning**
- `ShadowResultClass` = `preload("res://godot/scripts/systems/lighting/shadow_result.gd")`
- `WallEdgeDataClass` = `preload("res://godot/scripts/world/wall_edge_data.gd")`

**Public vars**
- `var blocked_cells: Dictionary = {}`
- `var blocked_edges: Dictionary = {}`
- `var room_size: Vector2i = Vector2i.ZERO`
- `var obstacle_heights: Dictionary = {}`
- `var near_band_ratio: float = 0.65`
- `var min_blocker_height: int = 1`
- `var height_tier_length: Dictionary = {0: 0, 1: 1, 2: 2, 3: 3, 4: 4}`
- `var light_height_factor: Dictionary = {0: 1.6, 1: 1.4, 2: 1.2, 3: 0.9, 4: 0.6}`
- `var distance_stretch: float = 0.06`
- `var max_shadow_length: int = 6`

**Public API**
- `func project_light(light):`
- `func set_blocked_cells(cells: Dictionary) -> void:`
- `func set_blocked_edges(edges: Dictionary) -> void:`
- `func set_obstacle_heights(heights: Dictionary) -> void:`
- `func set_room_size(size: Vector2i) -> void:`

---

### `shadow_result.gd`

`class_name ShadowResult` · extends `RefCounted` · 144 lines

`godot/scripts/systems/lighting/shadow_result.gd`

> ShadowResult — Grid-based shadow projection result Stores computed shadow topology from a single light source. Designed for: - auditability (can inspect exact tile classifications) - determinism (same light always produces same result) - extensibility (supports all 5 visibility classes) Does NOT: - render (that's ShadowOverlay's job) - cache (caller manages lifetime) - perform physics (discrete grid only)

**Public vars**
- `var fully_lit_tiles: Dictionary = {}`
- `var dim_tiles: Dictionary = {}`
- `var penumbra_tiles: Dictionary = {}`
- `var shadow_tiles: Dictionary = {}`
- `var deep_shadow_tiles: Dictionary = {}`
- `var source_light: LightSource = null`
- `var computed_tile_count: int = 0`

**Public API**
- `func add_tile(cell: Vector2i, visibility_class: String) -> void:`
- `func is_shadowed(cell: Vector2i) -> bool:`
- `func get_visibility_class(cell: Vector2i) -> String:`
- `func get_tiles_by_class(visibility_class: String) -> Array[Vector2i]:`
- `func merge(other: ShadowResult) -> void:`
- `func clear() -> void:`

---

### `voxel_light_field.gd`

`class_name VoxelLightField` · extends `RefCounted` · 917 lines

`godot/scripts/systems/lighting/voxel_light_field.gd`

> VoxelLightField — per-voxel light BUCKET data (VL-01, VOXEL_LIGHT_MASTER_PLAN). The single seam between tactical lighting (LightRegistry / ShadowProjector, GU resolution) and every VISUAL consumer. VoxelBoard.apply_light_field() reads it to repaint faces; future vision modes (thermal / night / X-ray) query it instead of touching tilemaps. Canon split preserved: this consumes LightSource.visual_energy, never tactical_energy — visual brightness is not tactical visibility. Deterministic and discrete: same lights + same layout always produce the same bucket per (cell, level). No per-frame work — built on lighting_rebuilt, queried lazily with a cache.

**Constants / tuning**
- `TRACKED_NONE` = `0`
- `TRACKED_LIVE` = `1`
- `TRACKED_PRED` = `2`
- `FACE_SOOT_BASE` = `BlastCalculator.FACE_SOOT_CHAR + 1`

**Public vars**
- `var ambient_intensity: float = 0.15`
- `var no_lights_bucket: int = -1`
- `var vertical_gu_per_storey: float = 0.5`
- `var inner_full_ratio: float = 0.45`
- `var face_top_factor: float = 1.00`
- `var face_se_factor: float = 0.74`
- `var face_sw_factor: float = 0.48`
- `var face_enclosed_factor: float = 0.30`
- `var ao_strength: float = 0.55`
- `var under_structure_factor: float = 0.68`
- `var micro_jitter_buckets: int = 0`
- `var glass_roof_transmission: float = 0.35`

**Public API**
- `func set_roofs(slabs: Array) -> void:`
- `func add_roof_column_below(key: Vector3i, out: Dictionary) -> void:`
- `func build(lights: Array, shadow_results: Array, top_wall_level: int, occupancy: Dictionary = {}, under_structure: Dictionary = {}, geometry_only: bool = false, live_changes: Variant = null, pred_erased: Variant = null) -> void:`
- `func occupancy_differences(other: Dictionary) -> Array[Vector3i]:`
- `func has_stale_subset() -> bool:`
- `func stale_cells() -> Dictionary:`
- `func clear_stale_accum() -> void:`
- `func clear_caches() -> void:`
- `func gus_in_light_range(light) -> Array:`
- `func warm_for(cell: Vector2i, level: int) -> int:`
- `func set_lights(lights: Array, shadow_results: Array) -> void:`
- `func is_buried(cell: Vector2i, level: int) -> bool:`
- `func buckets_for_level(level: int, cells: Array, maps: Dictionary, origin: Vector2i, width: int, height: int) -> PackedByteArray:`
- `func live_occupancy_or_null() -> Variant:`
- `func occupancy_byte_maps() -> Dictionary:`
- `func bucket_for(cell: Vector2i, level: int) -> int:`
- `func micro_jitter_offset(cell: Vector2i, level: int) -> int:`
- `func surface_factor(cell: Vector2i, level: int) -> float:`

---

### `liquid_agent_status.gd`

`class_name LiquidAgentStatus` · extends `RefCounted` · 144 lines

`godot/scripts/systems/liquid_agent_status.gd`

> LiquidAgentStatus — what a liquid leaves ON the agent after the dose (M6 F5, the per-liquid rules ratified by the Director on 2026-10-18): - BURNING (oil in flames, lava: `ignites_agent` / `ignites`): `BURN_TURNS` turns, each turn's end adds `BURN_DOSE` to the dose; a liquid that `extinguishes` (clean water, caribe) under the agent puts it out at once. - CHILLED (cryogenic: `status` "chilled"): every turn ENDED in it adds one point of chill, at most `CHILL_MAX`; a turn ended out of it takes one away; the next turn starts with that many AP fewer. - MARKED (biohazard: `marks_agent`): the agent carries the stain for `MARK_TURNS` turns after the last contact (a guard's reaction is the AI milestone). - GLOWING (nuclear: `light.agent`): while the dose that liquid gave is above zero, the agent is a small cool light (a TACTICAL one: it counts for the exposure). - SINKING (quicksand: `trap.sink_per_turn_when_still`): every turn ended in it WITHOUT having moved sinks the agent that many voxels; leaving the liquid resets it. The sink is the depth the rules read for that liquid (so above `LiquidExposure.SHALLOW_VOXELS` it holds and is deep). Pure: the room feeds it the liquid under the agent at each step and at each turn's end and reads back what to apply. No node, no autoload.

**Constants / tuning**
- `BURN_TURNS` = `2`
- `BURN_DOSE` = `0.25`
- `CHILL_MAX` = `2`
- `MARK_TURNS` = `5`

**Public vars**
- `var burning: int = 0`
- `var chill: int = 0`
- `var marked: int = 0`
- `var glow_kind: String = ""`
- `var glow_spec: Dictionary = {}`
- `var sink: float = 0.0`
- `var sink_kind: String = ""`
- `var moved: bool = false`

**Public API**
- `func reset() -> void:`
- `func rule_depth(info: Dictionary) -> float:`
- `func on_step(info: Dictionary, on_fire: bool) -> bool:`
- `func settle(info: Dictionary) -> void:`
- `func on_turn_end(info: Dictionary, on_fire: bool, dose: float) -> float:`
- `func on_turn_start() -> int:`
- `func is_glowing() -> bool:`

---

### `liquid_corrosion.gd`

`class_name LiquidCorrosion` · extends `RefCounted` · 67 lines

`godot/scripts/systems/liquid_corrosion.gd`

> LiquidCorrosion — what a corrosive liquid does to the voxels it touches (M6 F5, Director 2026-10-18), counted in liquid turns of CONTACT. `gameplay.corrodes` lists what the liquid attacks, `gameplay.corrode_turns` how many turns of contact it takes: - `metal` (a voxel of the metal family: a grating's bars), `paper` / `cardboard` (the paper family), `cloth` (the fabric family): the voxel DISSOLVES (destroyed, and what it held up falls by the support rule). - `floor` (the bed under the liquid) and `curb` (the sides that hold it), any other material: the voxel takes a CORROSION MARK (the crack decal) and stays. Nothing opens by itself: the Director's rule that a body never spills over what holds it stands. The count of a voxel keeps what it reached while the level drops below it, and goes on when the liquid comes back. Pure: the room hands it, each turn, the voxels in contact (key -> category, `category_of`) and applies what it returns.

**Constants / tuning**
- `DISSOLVE` = `"dissolve"`
- `MARK` = `"mark"`

**Public vars**
- `var turns: int = 6`

**Public API**
- `func setup(gameplay: Dictionary) -> void:`
- `func is_active() -> bool:`
- `func category_of(family: String, on_bed: bool) -> String:`
- `func tick(contacts: Dictionary) -> Dictionary:`
- `func count_of(key: Vector3i) -> int:`

---

### `liquid_exposure.gd`

`class_name LiquidExposure` · 69 lines

`godot/scripts/systems/liquid_exposure.gd`

> LiquidExposure — what standing in a liquid does to an agent, as pure functions of a liquid's `gameplay` block (`LiquidRegistry`). M6 F3 (`MATERIALS_MASTER_PLAN` §6). Director, 2026-10-17: lethal in the DEEP, much less on top, and the more contact the worse. So the agent carries a DOSE in 0..1: every step taken into a liquid and every turn ended inside one adds the liquid's rate for the depth (`shallow` up to `LiquidRegistry.SHALLOW_VOXELS` of depth, `deep` above), a turn spent out of it lowers the dose by `recovery`, and a dose of 1 is lethal. Deep water of a lethal liquid is not walkable at all (a blocked path: the player resolves it from outside, with a valve, a grate, a blast).

**Constants / tuning**
- `SHALLOW_VOXELS` = `2.0`
- `STEP_SHARE` = `0.34`
- `NO_DEPTH` = `0.05`

---

### `liquid_field.gd`

`class_name LiquidField` · extends `RefCounted` · 91 lines

`godot/scripts/systems/liquid_field.gd`

> LiquidField — the liquids of the open map as the rules see them: a lookup from a GU cell to the liquid standing in it and how deep. M6 F3. It owns nothing: each body is a `FluidPlane` (the turn's truth, ticked by its `LiquidSheet3D`) plus the liquid's id; the field only READS the planes, so there is one truth. It reads the plane's COMMITTED depths (the last complete tick), never the live ones the sheet draws. A cell is wet when the deepest plane cell inside that GU holds more than `LiquidExposure.NO_DEPTH`.

**Constants / tuning**
- `LiquidRegistryRef` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `PLATE_GAMEPLAY` = `{"wade_ap": 0}`
- `ICE_GAMEPLAY` = `{"wade_ap": 0, "slippery": true}`
- `PLATE` = `1`
- `ICE` = `2`

**Public API**
- `func clear() -> void:`
- `func add_body(kind: String, rect: Rect2, plane: RefCounted, surface: RefCounted = null) -> void:`
- `func bodies() -> Array:`
- `func count() -> int:`
- `func at_cell(cell: Vector2i) -> Dictionary:`
- `func extinguishes_at(gu: Vector2) -> bool:`
- `func set_source_rate(body: int, source: int, rate: float) -> bool:`

---

### `liquid_fire.gd`

`class_name LiquidFire` · extends `RefCounted` · 266 lines

`godot/scripts/systems/liquid_fire.gd`

> LiquidFire — a flammable liquid on fire (M6 F5, `MATERIALS_MASTER_PLAN` §6). One per body whose liquid is `gameplay.flammable`. It owns WHICH cells of the body's `FluidPlane` burn (a byte a cell, the plane's own grid) and nothing else: the water is the plane's, the flames are drawn by the sheet's shader (real time, so they loop while the game is paused), the agent's dose is the Room's. RULES (Director, 2026-10-17): anything explosive, an incendiary arrow or a shot lights it (`ignite`); the fire runs a few GU a turn along the wet cells (`gameplay.fire.speed`), then burns on, eating the oil a little each turn (`burn`) until the cell is dry; water or an extinguisher puts a cell out; a burning cell is lethal to stand in (`dose_step` / `dose_turn`, added to the liquid's own dose). Pure and deterministic: the same ignitions and turns give the same cells, so a checkpoint can keep `state()` and restore it.

**Constants / tuning**
- `NO_DEPTH` = `0.05`
- `DEFAULT_SPEED` = `3.0`
- `DEFAULT_BURN` = `0.15`
- `DEFAULT_DOSE_STEP` = `0.5`
- `DEFAULT_DOSE_TURN` = `0.5`
- `SWEEP_SECONDS` = `0.9`
- `BLAST_FRONT_GU_S` = `7.0`
- `RISE_PER_S` = `4.0`
- `FALL_PER_S` = `1.1`
- `HOT_LEVEL` = `0.35`
- `FULL_DEPTH` = `0.5`
- `OXYGEN_REACH_GU` = `1.0`
- `STARVED` = `0.1`
- `VOXEL_GU` = `0.125`

**Public vars**
- `var plane: RefCounted = null`
- `var burning: PackedByteArray = PackedByteArray()`
- `var speed_gu: float = DEFAULT_SPEED`
- `var burn_per_turn: float = DEFAULT_BURN`
- `var dose_step: float = DEFAULT_DOSE_STEP`
- `var dose_turn: float = DEFAULT_DOSE_TURN`
- `var visual: PackedFloat32Array = PackedFloat32Array()`
- `var hot_cells: PackedInt32Array = PackedInt32Array()`
- `var oxygen: PackedFloat32Array = PackedFloat32Array()`
- `var headroom_gu: PackedFloat32Array = PackedFloat32Array()`
- `var base_color: Color = Color(0.0, 0.0, 0.0, 0.0)`
- `var out_cells: PackedInt32Array = PackedInt32Array()`
- `var out_by_water: PackedByteArray = PackedByteArray()`
- `var version: int = 0`

**Public API**
- `func setup(fluid_plane: RefCounted, spec: Dictionary) -> void:`
- `func recompute_oxygen() -> void:`
- `func count() -> int:`
- `func centre_of(i: int) -> Vector2:`
- `func ignite(centre: Vector2, radius: float) -> int:`
- `func extinguish_rect(rect: Rect2) -> int:`
- `func extinguish_all() -> void:`
- `func tick(put_out: Callable = Callable()) -> void:`
- `func advance_visual(dt: float) -> bool:`
- `func burning_at(cell: Vector2i) -> bool:`
- `func state() -> PackedByteArray:`
- `func restore(saved: PackedByteArray) -> void:`

---

### `liquid_fire_lights.gd`

`class_name LiquidFireLights` · extends `RefCounted` · 120 lines

`godot/scripts/systems/liquid_fire_lights.gd`

> LiquidFireLights — a burning body lights its surroundings (Director, 2026-10-18): a few `LightSource`s along the body, each following the flame of the plane cells under it. TACTICAL (Director, 2026-10-18: "praticamente todas as luzes serao taticas, vamos acender e apagar para abrir caminhos"): the lights are registered in the `LightRegistry` (through `LightingController.add_extra_lights`) and are ACTIVE only while lit, so the shadow projector and the exposure system see a fire like a lamp; the room flips `active` with a hysteresis and re-projects the tactical layer on the flip. The board itself is lit by the CPU light buckets (`VoxelLightField`), never by Godot lights (they cost on the Mali, see the R3D-SPIKE-3D record): a fire is the same thing a lamp is, a light the field reads, plus a `warmth` that tints what it reaches (the cell plane's A channel). The field takes the BRIGHTEST light on a cell (not the sum), so a fire shows where the map's own lamps leave it dim: a dark scene is what lets it read. A light is ON while the flame under its patch (`LiquidFire.visual`) is lit, and its glow GROWS outward `GROW_GU` a step (`LightSource.reach`: a cell at distance d takes `clamp(reach - d, 0, 1)` of the light, so each ring fades in), and shrinks the same way when it goes out. The flame's breathing is the shader's (`fire_time`), never a repaint.

**Constants / tuning**
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`
- `DEFAULT_RADIUS` = `5`
- `DEFAULT_SPACING_GU` = `2.0`
- `DEFAULT_WARMTH` = `0.65`
- `DEFAULT_INNER` = `0.5`
- `DEFAULT_ENERGY` = `1.0`
- `ON_FROM` = `0.2`
- `OFF_BELOW` = `0.1`
- `GROW_GU` = `0.5`
- `STEP_S` = `0.3`

**Public vars**
- `var lights: Array = []`

**Public API**
- `func setup(burn: RefCounted, rect: Rect2, spec: Dictionary) -> void:`
- `func tick(delta: float, can_step: bool) -> Dictionary:`
- `func annulus_gus(light, a: float, b: float) -> Array:`

---

### `liquid_glow.gd`

`class_name LiquidGlow` · extends `RefCounted` · 30 lines

`godot/scripts/systems/liquid_glow.gd`

> LiquidGlow — a body that is ITSELF a light (M6 F5, Director 2026-10-18): lava glows warm wherever it stands, a nuclear liquid glows faintly cool (phosphorescent). It is the source `LiquidFireLights` reads for a fire (a `plane` and a `visual` level per plane cell), so the lights, their growth and their tactical flip are the fire's own mechanism: a cell is lit while it is wet (`refresh`, once a liquid turn), at the full level.

**Constants / tuning**
- `NO_DEPTH` = `0.05`

**Public vars**
- `var plane: RefCounted = null`
- `var visual: PackedFloat32Array = PackedFloat32Array()`

**Public API**
- `func setup(fluid_plane: RefCounted) -> void:`
- `func refresh() -> void:`

---

### `liquid_registry.gd`

`class_name LiquidRegistry` · 279 lines

`godot/scripts/systems/liquid_registry.gd`

> LiquidRegistry — the liquids a designer can place: `liquids/<id>.json`, each a LOOK (and, later, the rules) as a table of named controls. M6 (2026-10-17). A liquid is data: `{id, note, params: {control: value}}`. The controls are the shader's uniforms (`water_study3d.gdshader`) under a schema (`PARAMS`: type, range, what it does), so a designer makes a variation by overriding a few of them on a placement, or a new liquid by copying a file, and a procedural generator can draw each control from its range. A bad row is reported with its path and lands in `load_errors` (`JsonFile`, AUDIT 2026-10-07); an unknown control or an out-of-range value is loud and never silent. Colours are `[r, g, b, a]` (or `[r, g, b]`), 0..1. `flow` is not a control: a placement carries it.

**Constants / tuning**
- `DIR` = `"res://liquids"`
- `OWNER` = `"LiquidRegistry"`
- `PARAMS` = `{ "mode": ["int", 0, 3, "which layers: 0 tint only, 1 + dots, 2 + surface (waves, foam, rings, bubbles), 3 both"], "flow_speed": ["float", 0.0, 1.5, "how fast the water (and what floats on it) travels along the flow, GU per second"], "time_scale": ["float", 0.0, 3.0, "the pace of the whole animation: 0 frozen (ice), 1 usual, 2 twice as fast"], "detail_strength": ["float", 0.0, 2.0, "how strongly dots, rings, bubbles, foam and glints read: low = soft, the bed shows through"], "wave_amount": ["float", 0.0, 2.0, "the colour bands and glints of the surface"], "ring_amount": ["float", 0.0, 2.0, "the ring ripples drifting on the surface"], "foam_amount": ["float", 0.0, 2.0, "the foam along the curbs"], "bubble_amount": ["float", 0.0, 2.0, "small bubbles on the surface: 0 none, 1 usual, 2 many"], "pop_bubbles": ["float", 0.0, 2.0, "slow bubbles that swell and burst with a ring"], "stipple_alive": ["float", 0.0, 1.0, "the dots (mode 1 or 3): HIGHER = FEWER dots; 0.42 is dense, 0.8 sparse"], "dot_cells": ["float", 4.0, 30.0, "the dots' grid per GU: lower = bigger dots"], "froth": ["float", 0.0, 1.5, "white foam patches, packed with tiny bubbles"], "scum": ["float", 0.0, 1.5, "floating clumps (algae, flesh, charred rock): how much of them"], "scum_cut": ["float", 0.3, 0.9, "clump threshold: HIGHER = sparser clumps"], "scum_scale": ["float", 1.0, 12.0, "clump size: LOWER = bigger clumps"], "junk": ["float", 0.0, 1.0, "floating rubbish (planks, cardboard, plastic, cans)"], "junk_skip": ["float", 0.0, 1.0, "HIGHER = fewer pieces of rubbish"], "oil": ["float", 0.0, 2.0, "iridescent oil slicks"], "oil_cut": ["float", 0.0, 1.0, "slick coverage: LOWER = the film covers more"], "glow": ["float", 0.0, 2.0, "slow pulsing bright patches (phosphorescence, heat)"], "caustics": ["float", 0.0, 2.0, "the sun's light network on the bed (clear shallows)"], "depth_shade": ["float", 0.0, 2.0, "the channel's depth: the curbs' shade and a deeper middle"], "crust": ["float", 0.0, 1.0, "plates covering the surface (cooled lava, ice floes): 0 none, 1 all"], "crack_scale": ["float", 1.0, 10.0, "plates per GU: HIGHER = smaller plates"], "rain": ["float", 0.0, 1.0, "rain rings on the surface (weather: any exposed water)"], "deep_color": ["color", 0.0, 1.0, "the colour of the deep part and its opacity (alpha)"], "shallow_color": ["color", 0.0, 1.0, "the colour of the shallow part and its opacity (alpha)"], "light_color": ["color", 0.0, 1.0, "foam, rings, bubbles, glints and glow"], "dirt_color": ["color", 0.0, 1.0, "the dots as specks of this colour (alpha 0 = the dots take light_color)"], "scum_color": ["color", 0.0, 1.0, "the floating clumps"], "scum_top_color": ["color", 0.0, 1.0, "the clumps' lit tops (alpha 0 = the clump colour brightened)"], "scum_rim_color": ["color", 0.0, 1.0, "a glowing rim on the clumps (alpha 0 = a dark rim)"], "crust_color": ["color", 0.0, 1.0, "the plates"], "crack_color": ["color", 0.0, 1.0, "the cracks between plates"], }`
- `SHALLOW_VOXELS` = `2`
- `GAMEPLAY_KEYS` = `["fluidity", "wade_ap", "swim_ap", "noise", "smell", "slippery", "exposure", "status", "marks_agent", "footprint", "flammable", "fire", "ignites", "ignites_agent", "extinguishes", "corrodes", "corrode_turns", "light", "trap", "plates", "freezes_neighbours"]`
- `_SCALAR` = `{"fluidity": "number", "wade_ap": "number", "swim_ap": "number", "noise": "signed", "smell": "signed", "slippery": "bool", "status": "string", "marks_agent": "bool", "flammable": "bool", "ignites": "bool", "ignites_agent": "bool", "extinguishes": "bool", "corrode_turns": "number", "freezes_neighbours": "bool"}`
- `_NESTED` = `{ "exposure": {"shallow": "number", "deep": "number", "recovery": "number"}, "footprint": {"color": "rgb", "turns": "number"}, "fire": {"speed": "number", "burn": "number", "dose_step": "number", "dose_turn": "number", "light": "light", "base": "rgb", "base_share": "number"}, "trap": {"escape_ap": "number", "sink_per_turn_when_still": "number"}, "plates": {"walkable": "bool", "break_after_turns": "number"}, "light": {"body": "light", "agent": "light"}, }`
- `_LIGHT` = `{"radius": "number", "spacing": "number", "energy": "number", "warmth": "number", "inner": "number", "tint": "tint"}`
- `CORRODE_TARGETS` = `["metal", "paper", "cardboard", "cloth", "floor", "curb"]`

---

### `liquid_surface_state.gd`

`class_name LiquidSurfaceState` · extends `RefCounted` · 135 lines

`godot/scripts/systems/liquid_surface_state.gd`

> LiquidSurfaceState — the SOLID part of a body's surface, per plane cell (M6 F5, Director 2026-10-18): the cooled plates of a lava crust and the ice a cryogenic liquid leaves on the water it touches. - PLATES (`gameplay.plates` {walkable, break_after_turns}): every wet cell starts as an intact plate. A plate is ground: walkable, no dose, no wading. The first step on it starts its count; `break_after_turns` liquid turns later it BREAKS for good and the cell is the liquid below (lethal, blocked). The count runs whether or not the agent is still on it. - ICE (a liquid that `extinguishes`, i.e. water): a cell a cryogenic body touches freezes (`freeze`), for good: walkable, no dose, slippery. Pure over a `FluidPlane`'s grid (the rim included, never solid). The rules read it through `LiquidField`; the sheet draws it (vertex G = plate, vertex B = ice), bumping on `version`.

**Constants / tuning**
- `NO_DEPTH` = `0.05`
- `PLATE` = `1`
- `ICE` = `2`

**Public vars**
- `var plane: RefCounted = null`
- `var plates: bool = false`
- `var freezable: bool = false`
- `var break_after: int = 3`
- `var solid: PackedByteArray = PackedByteArray()`
- `var age: PackedInt32Array = PackedInt32Array()`
- `var version: int = 0`

**Public API**
- `func setup(fluid_plane: RefCounted, gameplay: Dictionary) -> void:`
- `func is_active() -> bool:`
- `func at_gu(cell: Vector2i) -> int:`
- `func step_on(cell: Vector2i) -> void:`
- `func tick_turn() -> PackedInt32Array:`
- `func freeze(cells: PackedInt32Array) -> int:`

---

### `localization_manager.gd`

`class_name LocalizationManager` · extends `Node` · 145 lines

`godot/scripts/systems/localization/localization_manager.gd`

**Signals**
- `signal language_changed(locale: String)`

**Constants / tuning**
- `SOURCE_DIR` = `"res://godot/localization/translations/"`
- `SOURCE_FILES` = `["system.csv", "ui.csv"]`
- `SETTINGS_PATH` = `"user://settings.cfg"`
- `SETTINGS_SECTION` = `"localization"`
- `SETTINGS_KEY` = `"locale"`

**Public vars**
- `var default_locale: String = "en"`
- `var supported_locales: PackedStringArray = ["en", "pt_BR"]`

**Public API**
- `func set_language(locale: String) -> void:`
- `func cycle_language() -> void:`

---

### `material_registry.gd`

`class_name MaterialRegistry` · 236 lines

`godot/scripts/systems/material_registry.gd`

> MaterialRegistry — Material definitions, pattern algorithms, and resistance (destroy/dent/crack) — D21 (EXPLOSION_REBUILD_MASTER_PLAN, 2026-08-06): material properties are registered dynamic data, never hardcoded and never map-coupled. Two-tier disk load (res:// then user://, user wins on collision), same pattern as BombRegistry/PropRegistry/WeaponRegistry. D19/D20: one row per material, surface-independent for behavior (this file). Texture identity is a SEPARATE axis (derived from the material id and `has_facade`; `BakePolicy.texture_for_material()` owned it until R3D-END). D34/E-SEAM-01 (Director, 2026-08-08): that axis is no longer surface-keyed either. A `has_facade` material renders EVERY surface — wall, roof and floor — from `facade_<id>`, tinted by `base_color` under MULTIPLY, so the three read as one material; only `has_facade == false` (organic ground) keeps the photographic `slab_<id>` source at WHITE. The WHITE-vs-tinted modulate was decided by the texture id's own prefix at bake time (the 2D bake's `_modulate_for_mode`, deleted at R3D-END), never by a field on this class — what changed is which ids reach it.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `MaterialRowsRef` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `StonePatternClass` = `preload("res://godot/scripts/systems/stone_pattern.gd")`
- `WoodPatternClass` = `preload("res://godot/scripts/systems/wood_pattern.gd")`
- `MetalPatternClass` = `preload("res://godot/scripts/systems/metal_pattern.gd")`
- `SurfaceRulesRef` = `preload("res://godot/scripts/systems/surface_rules.gd")`
- `RES_MATERIALS_DIR` = `"res://ASSETS/materials"`
- `USER_MATERIALS_DIR` = `"user://materials"`

**Public vars**
- `var registry: Dictionary = {}`
- `var load_errors: Array[String] = []`

**Public API**
- `func register(material: MaterialDef) -> void:`
- `func get_material(p_id: String) -> MaterialDef:`
- `func resolve(p_id: String) -> MaterialDef:`
- `func primary_of(p_id: String) -> String:`
- `func list_materials() -> Array:`
- `func count() -> int:`
- `func register_defaults() -> void:`
- `func load_from_disk() -> void:`

---

### `material_rows.gd`

`class_name MaterialRows` · extends `RefCounted` · 132 lines

`godot/scripts/systems/material_rows.gd`

> MaterialRows — reads the material rows (`<tier>/<id>/<id>.json`) and resolves SECONDARY materials, for every reader of a row. A SECONDARY material (Director, 2026-10-18: "materiais primarios -> objetos secundarios herdam os mesmos stats, mas tem uma textura particular") is a row that names its primary with `"inherits": "<id>"`: it takes every column of the primary it does not set itself (the balance numbers, the family, the tags, the colour, the surfaces), and keeps its OWN texture (`has_facade`, `facade_from`, `facade_mean`, `pattern_algorithm` are never inherited: the art is what makes it a separate row). An iron grating is `steel_dark` for a grenade, a shot, fire and support, and wears iron. The chain may be several deep; a missing primary or a cycle is loud (the row is still loaded, with what it set itself). Both readers of a row go through here (`MaterialRegistry`, `MaterialResistanceTable`), so a secondary is the same material to the renderer and to destruction. Pure static functions over plain Dictionaries: no autoload, safe in selftests.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `OWN_ONLY` = `["id", "inherits", "has_facade", "facade_from", "facade_mean", "pattern_algorithm"]`
- `MAX_DEPTH` = `8`

---

### `mem_stage.gd`

`class_name MemStage` · extends `RefCounted` · 188 lines

`godot/scripts/systems/mem_stage.gd`

> MemStage — DIAG-09 §1b: where in the boot does the memory actually go? The device census (2026-09-12, Moto G04s) established that PLAYGROUND costs **2.22 GB with nothing detonated**, leaving 589 MB of headroom on a 3.83 GB handset — and that our own TileSet atlases account for at most 163.8 MB of the 734 MB of graphics memory. **~570 MB is unexplained**, and three candidates were written down as guesses, deliberately not acted on. This is how the guessing is avoided: a marker at each boot stage, printing the process's own memory and the DELTA since the previous marker. The stage whose delta is large is the answer; the other two candidates are eliminated in the same run, without anyone having to be right in advance. ⚠️ WHY IT READS `/proc/self/status` AND NOT A GODOT API. Both engine-side instruments tried first returned null and are recorded as null in the plan: `RenderingServer.get_rendering_info(...)` reads 0.0 MB on desktop Forward+ AND on the device while the atlas is provably 163.8 MB, and `OS.get_static_memory_usage()` is debug-only — 1 340 MB in the editor build, 0.0 MB in the release APK. `/proc/self/status` is readable by the app itself on Android with no permission, and is the same accounting `dumpsys meminfo` reports from outside. ⚠️ WHAT IT CANNOT SEE. `VmRSS` does not include graphics driver memory — the `GL mtrack` figure that grew 734 MB → 1.05 GB across three detonations. A stage that allocates only GPU-side will move these numbers hardly at all. That is why `device_run.py --mem-poll` samples `dumpsys meminfo` alongside: the two instruments see different halves, and a stage invisible to BOTH is genuinely not where the memory went. Called as `MemStage.mark("label")` — a `class_name`, not an autoload, so it is reachable from `room_builder.gd` and other non-Node classes and survives a `godot --script` context where autoloads do not exist.

---

### `metal_pattern.gd`

`class_name MetalPattern` · extends `"res://godot/scripts/systems/material_registry.gd".PatternAlgorithm` · 32 lines

`godot/scripts/systems/metal_pattern.gd`

> MetalPattern — Sheen band across the face Simulates reflective specular highlight; smooth gradient

**Public API**
- `func shade(voxel_xy: Vector2i, _face: int, seed_val: int) -> float:`

---

### `model_paths.gd`

`class_name ModelPaths` · extends `RefCounted` · 35 lines

`godot/scripts/systems/model_paths.gd`

> ModelPaths — where every model lives under ASSETS/MODELS, the game's one place that knows (the Director, 2026-11-19). The game asks here instead of typing `res://ASSETS/MODELS/...`, so a reorganisation is an edit of this file. Its twin for the tools is `tools/asset_generation/model_paths.py`; the two must agree (that file's header has the layout): one folder per character, the stages inside it (source, base, work, game, textures). The game only ever reads `game/` and `textures/`.

**Constants / tuning**
- `MODELS` = `"res://ASSETS/MODELS"`
- `FIGURES` = `["female", "male"]`

---

### `noise_system.gd`

`class_name NoiseSystem` · 58 lines

`godot/scripts/systems/noise_system.gd`

**Constants / tuning**
- `NOISE_CHANCE_WALK` = `0.20`
- `NOISE_CHANCE_RUN` = `0.80`
- `NOISE_INTENSITY_WALK` = `0.5`
- `NOISE_INTENSITY_RUN` = `1.0`
- `NOISE_DECAY_PER_TURN` = `0.25`
- `NOISE_RADIUS` = `2`

**Public API**
- `func emit(tile: Vector2i, intensity: float) -> void:`
- `func decay_all() -> void:`
- `func get_intensity(tile: Vector2i) -> float:`
- `func get_noisy_tiles() -> Array:`
- `func clear() -> void:`

---

### `occlusion_set.gd`

`class_name OcclusionSet` · 1340 lines

`godot/scripts/systems/occlusion_set.gd`

> Occlusion Module — Computes which geometry occludes the agent POLICY: O1 — Occlusion is VIEW, not STATE - _occluded_cells is owned solely by this module - Never writes Voxel.visible, never uses dirty flag, never persists - Coordinates enter in BASE space; each view's turned geometry is built once (R3D-ROT) and picked by `view` POLICY: O4′ — One view-space formula, no rotation applied The map never rotates (one world, the camera turns); each view's geometry is the base turned once, at first use. POLICY: O5 — Depth is (x + y) in view-space, never z_index Isometric diamond layout: screen-y ∝ (x + y). Greater sum = nearer camera. POLICY: O7 — Glass does not occlude (a see-through pane hides nothing). A slice whose base material is glass is filtered out in _group_slices_by_edge() — see that function's header.

**Constants / tuning**
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `FaceMod` = `preload("res://godot/scripts/geometry/face.gd")`
- `SlabMod` = `preload("res://godot/scripts/geometry/slab.gd")`
- `MAX_RING` = `2`
- `ROOF_REACH` = `6`
- `ROOF_FADE` = `2`
- `ROOF_ADJACENT_CORNERS` = `true`
- `BASE_VISIBLE_LEVELS` = `2`
- `SMALL_ROOF_MAX_STRIPES` = `5`
- `_FACE_DIRS` = `[Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]`
- `FACE_DIRS` = `_FACE_DIRS`
- `MEMO_MAX` = `16`
- `_ROOF_NEIGHBOURS_4` = `[Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]`
- `_ROOF_NEIGHBOURS_8` = `[Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]`

**Public vars**
- `var silhouette_half_width_px: float = 52.0`
- `var silhouette_height_px: float = 222.0`
- `var view: String = "N"`
- `var base_voxel_size: Vector2i = Vector2i.ZERO`
- `var base_gu_size: Vector2i = Vector2i.ZERO`
- `var last_phase_usec: PackedInt64Array = PackedInt64Array([0, 0, 0, 0, 0])`
- `var last_tail_usec: PackedInt64Array = PackedInt64Array([0, 0, 0, 0, 0])`
- `var memo_enabled: bool = true`

**Public API**
- `func turn_voxel(p: Vector2i) -> Vector2i:`
- `func turn_gu(g: Vector2i) -> Vector2i:`
- `func near_dirs() -> Vector2i:`
- `func get_occluded_cells() -> Dictionary:`
- `func get_column_entries() -> Dictionary:`
- `func get_roof_gus() -> Dictionary:`
- `func is_empty() -> bool:`
- `func entry_at(column: Vector2i) -> Variant:`
- `func get_wireframe_by_level() -> Dictionary:`
- `func get_wireframe_lines_by_level() -> Dictionary:`
- `func get_recompute_count() -> int:`
- `func recompute(agent_cells, slices: Array, room_size: Vector2i, junction_columns: Array = [], ceiling_slabs: Array = []) -> void:`
- `func get_exposure() -> Dictionary:`
- `func compute_edge_occlusion(agent_cells: Array, slices_by_edge: Dictionary, _room_size: Vector2i) -> Dictionary:`
- `func prewarm_views(slices: Array) -> bool:`

---

### `paint_palette.gd`

`class_name PaintPalette` · 37 lines

`godot/scripts/systems/paint_palette.gd`

> PaintPalette — the named paints a painted surface can wear (`painted_metal@olive_drab`). A paint is ONE COLOUR. A surface that takes paint keeps its material (its detail, its family, its soot and light behaviour) and only its `albedo` changes, so repainting is a single shader parameter write: no texture, no material copy, no disk row. The grayscale facade of a material that has one stays the detail the paint is multiplied by (B2), and is the natural mask for wear later (chips that show the metal under the paint). It lives in code, not in `ASSETS/materials/` (git-ignored there) nor in a JSON the export filter would have to list: the palette is a short table that ships with the scripts.

**Constants / tuning**
- `PAINTS` = `{ "olive_drab": Color(0.30, 0.34, 0.17), "sand": Color(0.62, 0.55, 0.38), "navy": Color(0.14, 0.18, 0.30), "signal_red": Color(0.62, 0.12, 0.10), "bone_white": Color(0.78, 0.76, 0.70), "safety_yellow": Color(0.85, 0.68, 0.10),   ## the taser's cartridge (ITEMS_MASTER_PLAN §7.12) }`
- `SEPARATOR` = `"@"`

---

### `claim_grid.gd`

`class_name ClaimGrid` · extends `RefCounted` · 167 lines

`godot/scripts/systems/prediction/claim_grid.gd`

> ClaimGrid - the detonation plan's `cell_to_voxel`, without the 215 000-entry Dictionary of `Voxel` objects. R3D-CLAIMS C2. The plan's WALK used to build `Dictionary[Vector3i -> Voxel]` over every claim of the board (and `VoxelStore.walk_cache` kept it for the store's life: ~21 MB, and every `Voxel` object in it alive). The answer is already in the store: its dense grid knows which claim holds a cell, so this object answers `voxel_at()` / `has()` / `size()` from the grid and hands back the container's own `Voxel` for that claim (made on request, one per claim). Same answers as the Dictionary, "the last claim of a cell wins" included: a cell two claims hold answers for the one that comes last in claim order, which is what assigning in walk order did. A plan built over a board with no matching store (a fixture) has no grid to ask; it fills `put()` as the old walk did.

**Public vars**
- `var overlay: Dictionary = {}`
- `var anchored: Dictionary = {}`
- `var below_props: Dictionary = {}`

**Public API**
- `func put(key: Vector3i, voxel: Voxel) -> void:`
- `func voxel_at(key: Vector3i) -> Voxel:`
- `func damage_at(key: Vector3i) -> int:`
- `func material_at(key: Vector3i) -> String:`
- `func put_material(key: Vector3i, material: String) -> void:`
- `func standing_step_cost(key: Vector3i) -> int:`
- `func standing_material(key: Vector3i) -> Variant:`
- `func has(key: Vector3i) -> bool:`
- `func claim_at(key: Vector3i) -> int:`
- `func size() -> int:`
- `func is_empty() -> bool:`
- `func is_store_backed() -> bool:`

---

### `detonation_prediction.gd`

`class_name DetonationPrediction` · extends `RefCounted` · 165 lines

`godot/scripts/systems/prediction/detonation_prediction.gd`

> DetonationPrediction — PREDICTION_MASTER_PLAN §4, Task 4 (P-SLICE), 2026-08-09. One detonation being computed, as an object you can hold, advance a few milliseconds at a time, ask about, and throw away. `DetonationPlanBuilder` owns the pipeline and its phases; this owns the *handle*. The split matters for §5: a cache stores predictions, and a cache entry that is a bare `Dictionary` of pipeline internals would leak that pipeline into every consumer. ## Cancellation is free, and that is the entire payoff of Tasks 2 and 3 `cancel()` drops the state. There is no rollback, no restore set, nothing to undo — because nothing was done. Every phase writes only into the Delta and the build's own scratch dictionaries, so an abandoned prediction leaves the world byte-identical to how it found it. That property is asserted, not assumed: `blast_purity_selftest.gd` cancels a half-finished build mid-phase and snapshots all 7 mutable fields of all ~100 000 voxels either side. §3.2 rejected snapshot/restore partly on this: a restore-based design would have to enumerate its undo set perfectly on every cancellation, and a player sweeping a cursor across ten GUs cancels nine times. ## Best-effort budgets `step()` honours its budget BETWEEN chunks, never inside one, and two phases (SOOT, LIGHT) cannot be suspended at all — see `DetonationPlanBuilder`'s phase table and §8.8's measurements. A caller must treat the budget as a target, not a guarantee, and `worst_step_ms` is here so it can find out what it actually got instead of trusting the number it asked for.

**Constants / tuning**
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`

**Public vars**
- `var delta: WorldDelta = null`
- `var signature: String = ""`
- `var steps: int = 0`
- `var worst_step_ms: float = 0.0`
- `var worst_step_phase: String = ""`
- `var warmed: bool = false`

**Public API**
- `func begin(bomb_def, source_gu: Vector2i, ctx: Dictionary) -> void:`
- `func step(budget_ms: float) -> bool:`
- `func run(bomb_def, source_gu: Vector2i, ctx: Dictionary) -> WorldDelta:`
- `func cancel() -> void:`
- `func is_cancelled() -> bool:`
- `func is_done() -> bool:`
- `func progress() -> float:`
- `func phase_name() -> String:`
- `func profile_lines() -> Array[String]:`

---

### `prediction_cache.gd`

`class_name PredictionCache` · extends `RefCounted` · 216 lines

`godot/scripts/systems/prediction/prediction_cache.gd`

> PredictionCache — PREDICTION_MASTER_PLAN §5, Task 5 (P-CACHE), 2026-08-09. Holds finished predictions so that coming BACK to a target is free. The Director's own reason, and it is the right one: *"O jogador pode decidir mudar de GU na última hora (é o mais provável, a gente só pára de ficar mexendo quando acerta a que estava buscando), então temos que jogar fora e começar de novo rapidamente."* A cursor sweeping ten GUs generates ten predictions and discards nine. Coming back is the COMMON case, because the sweep is a comparison. ## The key, and why invalidation is deliberately blunt `(signature, world_revision)`. The signature is the action's own identity (bomb + target GU + perspective); the revision is a counter the world bumps on every committed mutation. A bumped revision drops the whole cache at once. That is coarse on purpose. §5.2: a precise dependency graph is a second system to get wrong, and the common case — nothing changes while the player is choosing a target — is served perfectly by the blunt version. Flagged there as revisitable, not as final. ## One prediction is pumped at a time, and a superseded one is CANCELLED §4.2: *"hover moves to another GU → previous request cancelled, not completed; cache keeps whatever finished."* A half-built prediction for a GU the player has already left is pure cost, so it is dropped rather than finished in the background. Cancelling is free (nothing was written — see `DetonationPrediction`), which is what makes "throw away and start again quickly" a real option instead of an expensive one. ## Sizing `max_entries` = 8 by default, and that is a SETTLED number rather than a provisional one (§5.4, Q3): the workload is one cursor comparing GUs, not a guard swarm. Guard AI is out of scope and gets its own system if it ever needs one, so nothing here is shaped around it.

**Constants / tuning**
- `DetonationPredictionClass` = `preload("res://godot/scripts/systems/prediction/detonation_prediction.gd")`

**Public vars**
- `var max_entries: int = 8`
- `var hits: int = 0`
- `var misses: int = 0`
- `var evictions: int = 0`
- `var cancellations: int = 0`
- `var invalidations: int = 0`

**Public API**
- `func request(signature: String, revision: int, bomb_def, source_gu: Vector2i, ctx: Dictionary) -> DetonationPrediction:`
- `func has_live(signature: String, revision: int) -> bool:`
- `func peek(signature: String, revision: int) -> WorldDelta:`
- `func pump(budget_ms: float) -> bool:`
- `func is_busy() -> bool:`
- `func invalidate() -> void:`
- `func size() -> int:`
- `func stats_line() -> String:`

---

### `prediction_reaper.gd`

`class_name PredictionReaper` · extends `RefCounted` · 79 lines

`godot/scripts/systems/prediction/prediction_reaper.gd`

> PredictionReaper - lets go of a finished cook's working state a few milliseconds a frame. R3D-LIGHT (2026-09-26, Moto g04s): `bump_world_revision()` at the commit cancels the cached job, `cancel()` drops the cook's state dictionary, and freeing that one object (every ring, cell-to-voxel and packaging table the cook built) took **115 ms** inside the commit frame. Dropping a reference is atomic, so the state is handed here instead and emptied entry by entry under a budget; whatever a frame does not reach waits for the next one. Nothing reads a retired state again: `cancel()` had already made it unreachable.

**Constants / tuning**
- `BIG_MEMBER` = `4000`
- `DRAINABLE` = `["cell_to_voxel"]`

---

### `walk_warmer.gd`

`class_name WalkWarmer` · extends `RefCounted` · 51 lines

`godot/scripts/systems/prediction/walk_warmer.gd`

> WalkWarmer - builds the detonation WALK's geometry indexes in idle frames, so the first grenade's cook does not. R3D-LIGHT (2026-09-26, Moto g04s): the WALK visits every claim (~215 000) to build `cell_to_voxel`, `flammable_cells` and `burn_cells`, ~950 ms of a cook's ~1.9 s. They depend on geometry alone, so `VoxelStore.walk_cache` keeps them for the store's life and a warm cook enumerates only the claims that can be a hole. The FIRST cook of a board would still pay the build, so `Room._rebuild_voxel_store()` hands the store here and the same walk runs `budget_ms` a frame until it is done. A cook that starts first simply walks cold (and publishes the cache itself); a rebuilt board abandons the job.

---

### `world_delta.gd`

`class_name WorldDelta` · extends `RefCounted` · 463 lines

`godot/scripts/systems/prediction/world_delta.gd`

> WorldDelta — PREDICTION_MASTER_PLAN §3.1, Task 3 (P-DELTA), 2026-08-09. **A description of what WOULD change, never a change.** An action is simulated into one of these; committing it is a separate, explicit act. That split is the whole plan: it is what lets the engine answer *"what would this grenade do"* without doing it, and therefore what lets a detonation be computed early (§4), cached (§5), thrown away when the player moves the cursor, or read by a HUD that must not damage anything to draw a number. It lives under `systems/prediction/`, not under `systems/destruction/`, deliberately — §0: *"Explosions are this layer's first consumer and its proving ground, not its owner."* ## The projection, and why it is not just a dictionary of new values Half of this class is `_by_voxel`: the answer to *"what would this voxel be if this Delta committed?"* Everything downstream of the damage step in `DetonationPlanBuilder` — soot derivation, occupancy, tile resolution, the census — used to read that answer off the real Voxel, because the damage had already been applied to it. With a pure builder there is nothing to read, so the projection has to answer instead. It models `Voxel.set_damage()` EXACTLY, including the two rules that are easy to miss and would silently produce a Delta that predicts the wrong thing: - **the early return.** An entry naming a state the voxel is already in writes nothing — and, critically, leaves the OTHER four fields at their older values. A projection that just overwrote would invent a fresh variant/substrate for a voxel that is going to keep its old one. - **`visible` follows DESTROYED only.** Nothing sets it back to true, so a voxel that was destroyed and is later marked DENTED stays invisible. That is pre-existing behaviour, and the projection reproduces it rather than tidying it up. ## What a Delta must not be trusted to survive `damage` entries and `touched_voxels` hold **live Voxel references**. They are valid only against the world revision the Delta was computed on — which is exactly what §5.2's cache key exists to enforce. A Delta that outlives a map reload points at freed objects; `touched` (plain `Vector3i` cells) is the field to read when a consumer needs to survive that.

**Constants / tuning**
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `P_STATE` = `0`
- `P_BLAST` = `1`
- `P_SIDE` = `2`
- `P_VISIBLE` = `5`

**Public vars**
- `var damage: Array = []`
- `var waves: Dictionary = { "destroy": {}, "dented": {}, "cracked": {}, "smoke": {}, "ember": {}, "debris": {}, "soot": {}, }`
- `var census: Dictionary = {}`
- `var gu_rings: Dictionary = {}`
- `var touched: Array[Vector3i] = []`
- `var touched_voxels: Array = []`
- `var reaped_voxels: Array = []`
- `var cost_ms: float = 0.0`
- `var scorch_writes: Dictionary = {}`
- `var glass_openings: Array = []`
- `var glass_crazes: Array = []`
- `var glass_shard_piles: Dictionary = {}`
- `var glass_remnants: Array = []`
- `var glass_rim_shards: Array = []`
- `var glass_shard_flights: Array = []`
- `var skylight_bursts: Array = []`
- `var blast_rubble: Array = []`
- `var blast_epicentre: Vector2 = Vector2.ZERO`
- `var blast_impacts: Array = []`
- `var blast_breaches: Array = []`
- `var blast_trickles: Array = []`
- `var blast_roof_rubble: Array = []`
- `var fire_char: Array = []`
- `var blast_source_gu: Vector2i = Vector2i.ZERO`
- `var burnt_cells: Dictionary = {}`
- `var light_field = null`
- `var light_changed_cells: Dictionary = {}`
- `var light_field_usable: bool = false`
- `var commit_split: Dictionary = {}`

**Public API**
- `func add_damage(entries: Array) -> void:`
- `func projections() -> Dictionary:`
- `func changes(voxel) -> bool:`
- `func projection_of(voxel) -> Array:`
- `func state_of(voxel) -> int:`
- `func commit(room = null, defer_rain: bool = false) -> void:`
- `func is_empty() -> bool:`

---

### `prop_def.gd`

`class_name PropDef` · 106 lines

`godot/scripts/systems/prop_def.gd`

> PropDef — Prop definition resource Describes a voxel prop (crate, pillar, container, etc.) Schema mirrors the file format and supports future destruction phase per-voxel granularity.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`

**Public vars**
- `var id: String`
- `var size_vox: Vector3i`
- `var layers: Array`
- `var material_zones: Dictionary`
- `var footprint_gus: Array[Vector2i]`
- `var anchored: bool = false`
- `var storeys: int = 1`
- `var gameplay: Dictionary`
- `var tags: Array[String]`
- `var mesh_tier: int = 0`
- `var mesh_size: Vector3 = Vector3.ONE`
- `var model_path: String = ""`
- `var slot: String = ""`
- `var vox_model: String = ""`
- `var vox_scale: int = 1`
- `var vox_materials: Dictionary = {}`
- `var surface_materials: Dictionary = {}`
- `var model_rotation_deg: Vector3 = Vector3.ZERO`
- `var weapon: String = ""`
- `var fragment_division: int = 0`
- `var hollow_shell: int = 0`

---

### `prop_registry.gd`

`class_name PropRegistry` · 212 lines

`godot/scripts/systems/prop_registry.gd`

> PropRegistry — Prop definitions catalog (two-tier: res:// + user://) User-tier props override res:// props on id collision, same pattern as MaterialRegistry and TextureResolver. SLOTS (PROP_PIPELINE_PLAN PP1, `ACTOR` D66): `props/slots/*.json` (two tiers) are `SlotDef`s; a `PropDef` with `slot` is one MODEL of that slot and several models of one slot coexist. `resolve_placement()` turns what a map names (a prop id, or a slot id) into a prop that FITS, walking the fallback chain when it does not: the model -> the slot's default model -> the slot's GENERIC (a plain box of the slot's size in the `generic` material) -> the generic box of the prop's own size. A rejection is one `push_warning` per prop id.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`
- `RES_PROPS_DIR` = `"res://props"`
- `USER_PROPS_DIR` = `"user://props"`
- `RES_SLOTS_DIR` = `"res://props/slots"`
- `USER_SLOTS_DIR` = `"user://props/slots"`

**Public vars**
- `var registry: Dictionary = {}`
- `var load_errors: Array[String] = []`
- `var slots: Dictionary = {}`
- `var family_of: Callable = Callable()`
- `var material_registry = null`

**Public API**
- `func register(prop_def) -> void:`
- `func get_prop(p_id: String):`
- `func count() -> int:`
- `func load_from_disk() -> void:`
- `func register_slot(slot: SlotDef) -> void:`
- `func models_for_slot(slot_id: String) -> Array:`
- `func resolve_placement(name: String, salt: String = "") -> Dictionary:`
- `func problems_of(def, slot: SlotDef) -> Array[String]:`

---

### `prop_validator.gd`

`class_name PropValidator` · 49 lines

`godot/scripts/systems/prop_validator.gd`

> PropValidator — does this model fit its slot? PURE: plain data in, a list of problems out (empty = it fits). PROP_PIPELINE_PLAN PP1 / `ACTOR` D66, D69. A rejection is never fatal and never silent: the registry walks its fallback chain (model -> the slot's default -> the slot's generic -> the `generic` box) and logs the FIRST problem once. This class only answers; it reads no file and no registry (the selftest feeds it literals; `family_of` is a Callable so a test needs no autoload). `stats` is `PropModelFit.stats(model)` (a mesh) or `PropVoxLibrary.stats(def, registry)` (a voxel model, which adds "claims" and "materials"): {"ok", "size": Vector3 (the fitted box), "triangles", "surfaces": Array[String], "finite"}.

---

### `prop_vox_library.gd`

`class_name PropVoxLibrary` · 89 lines

`godot/scripts/systems/prop_vox_library.gd`

> PropVoxLibrary — `.vox` models as destructible props: loads, builds and caches (PROP_PIPELINE_PLAN PP4, `ACTOR` D66/D69). A `PropDef` with `vox_model` is a VOXEL prop (mesh_tier 0): its `.vox` is scaled, mapped to registry materials, hollowed and centred on the footprint by `VoxPropBuilder`, then `VoxelBoard.register_vox_prop()` turns the result into `PropBlock`s — one per (GU, material), so every assumption the destruction code already makes (one material, one GU per block) still holds. They enter the `VoxelStore`, so light, soot, the charred tone, fire, blast and firearm damage, picking, rotation and save are the crate's, for free. Colour -> material: `vox_materials` maps a palette index (as a string) to a registry material id; an index with no entry takes the registry material whose `base_color` is nearest the palette colour (glass, ground, organic and generic rows are never candidates).

---

### `registries_autoload.gd`

extends `Node` · 144 lines

`godot/scripts/systems/registries_autoload.gd`

> Registries — Global autoload for MaterialRegistry and PropRegistry Replaces Engine.set_meta() pseudo-singletons with real Godot autoload. This fixes the SIGABRT crash on quit (FIX-SHUTDOWN-CRASH-01) caused by Engine.set_meta()-stored GDScript instances being destroyed during Main::cleanup() after ScriptServer::finish_languages() has begun dismantling the script language. Strategy: the AUTOLOAD is what fixes the crash — a real Node with a real lifetime, torn down before the script language is dismantled. The weak references below were belt-and-braces on top of that. REG-STRONG-01 (2026-08-13, measured): the belt was costing real work every frame it was worn. Nothing else in the game holds a registry, so each one was being collected between accesses and REBUILT FROM DISK on the next call — measured on one real grenade throw: the bomb registry re-read `bombs/*.json` **4 times**, the material registry re-scanned `materials/*.json` **twice**. They are strong refs now.

**Constants / tuning**
- `SecondaryTablesRef` = `preload("res://godot/scripts/systems/secondary_tables.gd")`
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`
- `PropRegistryClass` = `preload("res://godot/scripts/systems/prop_registry.gd")`
- `BombRegistryClass` = `preload("res://godot/scripts/systems/destruction/bomb_registry.gd")`
- `WeaponRegistryClass` = `preload("res://godot/scripts/systems/destruction/weapon_registry.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`

**Public vars**
- `var material_registry: MaterialRegistryClass:`

**Public API**
- `func ensure_material_registry() -> MaterialRegistryClass:`
- `func ensure_prop_registry() -> PropRegistryClass:`
- `func get_material_registry() -> MaterialRegistryClass:`
- `func ensure_bomb_registry() -> BombRegistryClass:`
- `func get_bomb_registry() -> BombRegistryClass:`
- `func ensure_weapon_registry() -> WeaponRegistryClass:`
- `func get_weapon_registry() -> WeaponRegistryClass:`
- `func ensure_file_map_source() -> FileMapSourceClass:`

---

### `save_state.gd`

`class_name SaveState` · extends `RefCounted` · 380 lines

`godot/scripts/systems/save_state.gd`

**Constants / tuning**
- `VoxelWeaknessRef` = `preload("res://godot/scripts/systems/destruction/voxel_weakness.gd")`
- `ShotProjectilesRef` = `preload("res://godot/scripts/geometry/shot_projectiles3d.gd")`
- `FORMAT_VERSION` = `3`
- `OLDEST_READABLE_VERSION` = `1`
- `DEFAULT_SAVE_PATH` = `"user://save_01.json"`

---

### `scenario_draw.gd`

`class_name ScenarioDraw` · extends `RefCounted` · 37 lines

`godot/scripts/systems/scenario_draw.gd`

> ScenarioDraw — wait for the next DRAWN frame, but never forever. `await RenderingServer.frame_post_draw` returns only after a frame is actually drawn. A harness window sits off-screen (`--position 4000,4000`, so it never pops up over the Director's work) and macOS sometimes treats such a window as occluded: the engine then keeps running process frames flat out (`DisplayServerMacOS::can_any_window_draw()` is false, no draw is issued, ~100 % CPU) and every `await RenderingServer.frame_post_draw` waits for ever. Found 2026-10-06 after FOUR intermittent "hangs" (a scenario that never reached its next step; a `verify.py --baseline` boot that timed out), by sampling a hung process: its main thread was in ordinary `SceneTree::process` work and no drawing symbol appeared anywhere in the stack. ⚠️ THE CAUSE IS INFERRED, NOT PROVEN: the stack showed ordinary frames, `can_any_window_draw()` being asked and no draw issued; before this change about 3 of 6 runs of one GLASS scenario hung, after it 14 of 14 ran clean, but the fallback was never seen firing (no warning in those 14), and a minimised window still draws, so the condition could not be forced. If a hang ever shows with this in place, the cause is something else. So: wait for the draw, but if `WAIT_FRAMES` process frames pass without one, say so (a warning) and force one (`RenderingServer.force_draw`), which draws the viewports whether or not the OS thinks the window is visible. A capture taken after it is a real frame. In gameplay the window is visible, a draw comes every frame and this costs nothing.

**Constants / tuning**
- `WAIT_FRAMES` = `20`

---

### `scenario_runner.gd`

extends `Node` · 950 lines

`godot/scripts/systems/scenario_runner.gd`

> ScenarioRunner — a measured session a finger does not have to perform. TEL-06a (DEVICE_DIAGNOSTICS_MASTER_PLAN §14). The benchmark detonates by calling `detonate_active()` directly, so it never ran the framing, zoom or pan a player does, and DIAG-16 (§10.16) showed those decide the board's cost more than the blast does. A scenario is a list of the steps a human would take, written as DATA and run through the same Room entry points the HUD and the camera gestures reach. FORMAT — one `DevFlags` value, `SCENARIO`, steps separated by `;` (or newlines): SCENARIO=framing portrait; centre agent; zoom 0.5; wait 20; mark z050; quit framing portrait|landscape|desktop   M portrait, M landscape (§13 Q5 (a)), or D zoom <z>                             through the camera's own clamp centre agent | centre <x>,<y>        camera onto the agent or a GU wait <seconds>                       real time frames <n>                           rendered frames mark <label>                         a `scenario.mark` boundary for the analyzer window <W>x<H>                       desktop only: emulate a phone's aspect detonate <index>                     dev grenade #index, camera on it, menu path; waits for the blast to end (TEL-06b) throw <index> <x,y>                  RETIRE-2: dev grenade #index THROWN to the GU x,y through the real throw (the agent's release, the arc, the landing hop, the roll, the fuse, the blast); returns at once, so follow it with `frames`/`capture_at` aim <x,y>                            RETIRE-2D: the grenade targeting preview on a GU (the perimeter, the dome, the arc, the shrapnel rays, the footprint and the virtual grenade), as a player aiming; stays open canvas_check <name>                  RETIRE-2D: prints `[CANVAS-CHECK] <name> examined=N canvas=M <names>`: how many overlays that have a 3D target there are, and which of them are painting the 2D canvas instead capture <name>                       the root viewport to captures/<name>.png (the external files dir on Android) capture_at <beat> <offset> <name>    RENDER3D R3D-0: ARM a capture for INSIDE the next blast — taken <offset> after the Room names <beat> (`Room.blast_beat`). The beat is written with `_` for a space (`SOOT_FADE`); the offset is frames (`2f`) or seconds of process delta (`1.5s`) — the clock the consequence channel and the embers age on, so a 2D and a 3D run at very different frame times photograph the same moment of the effect. Arm it BEFORE `detonate`, which returns only once the blast is over. probe <name>                         RENDER3D R3D-0: a `BoardProbe` dump of the voxel state to probes/<name>.txt (same dir as capture); compare with board_probe.py alloc objects|packed|bytes <count>   RENDER3D R3D-0 instrument: hold <count> `Voxel` objects / packed int32 cells / bytes until quit, for --mem-poll to read container_stats <name>               R3D-CLAIMS C2: prints how many released containers were converted back to full `Voxel` objects and how many single handles were made (`VoxelContainer.Stats`) probe_store <name>                   RENDER3D R3D-1b: the same dump, read from the shadow `VoxelStore` (`VOXEL_STORE=1`) shoot <guard index>                  R3D-1b gate: a shot through the menu entry points needs that guard to exist (GLASS has none: the step aborts the scenario) reload                               R3D-1b gate: F2's `load_map()` on the current map save_restore                         R3D-1b gate: SaveState capture → reload → restore perspective N|E|S|W                  R3D-1b gate: a rotation through `_set_perspective()` view_mode dev|light|heat|numbers|ruler   flips one analysis aid, through the same toggles the HUD and the F-keys reach (the dev overlays under a camera yaw need a scenario to switch them on; call it again to flip it back) pick_check <name>                    touch picking in the CURRENT view: the centre of every on-screen cell goes through the real pick (`_screen_to_tile`) and must come back as that cell (or the standing prop that covers it); prints `[PICK-CHECK]` (tools/persistent/pick_gate.py reads it) world_check <name>                   the maths the air overlays (tracer, throw arc, aim dome, lamps) stand on, in the CURRENT view: where `WorldCanvas3D.lift()` puts fixed points (world state, must not move with the view) and whether `screen_axes()` is what the camera really does to a grid step; prints `[WORLD-CHECK]` (tools/persistent/world_gate.py) relight                              R3D-13: the map-wide light repaint on the CURRENT world, in place — what a rotation or a restore runs, without either (a probe before and after names what the incremental light left different from a full relight) flood <mode>                         MATERIALS F12 feasibility bench: the WHOLE playable floor under water, as one body. plane05 / plane025 = a `FluidPlane` of 0.5 / 0.25 GU cells (no walls: every cell is active, the upper bound) driven by a source, ticked every 0.3 s, drawn by a driven `LiquidSheet3D`; ch1 / ch4 / ch8 = that many copies of PIPE_LAB's real channel (1.5 x 10 GU, 0.5 GU cells since F8, source + drain, ch8q = 8 of them at the old 0.25 GU cells, closed curb), each with its own driven sheet: the M6 F8 cost of N bodies; level = one flat sheet and no sim (the "level model"); off = remove it. Prints `[FLOOD]` lines (`Room.scenario_flood`) struct_audit                         ROOF_MASTER_PLAN RF-G G3: asks `StructuralSupport` about EVERY standing voxel of the map and prints how many have no support (an intact map must say 0) and what the walk cost (`Room.scenario_struct_audit`) struct_cut                           RF-G G3 bench: dev flag `STRUCT_CUT=<material>,<levels>` destroys the foot of every voxel of that material, then the support service runs roof_gravity                         ROOF_MASTER_PLAN v0.28: every soft roof (fabric) lets go under gravity alone and becomes a cloth hanging from what held it (`Room.scenario_roof_gravity`) passages <label>                     RENDER3D R3D-1c: every edge's passage class, as a count and a digest occ_bench <x,y> <x,y> <reps>         R3D-7 instrument: put the agent on the two cells in turn <reps> times through the real occlusion path (`_recompute_occlusion`), one frame apart, and print the set / 3D cutaway / total cost place_guard <i> <x,y>                R3D-7: guard <i> onto a cell (position only), vision refreshed choke <i>                            MOVEMENT §4.2: the agent, beside guard <i> and behind him, takes him in the chokehold (`Chokehold`); returns when it is over snap <i>                             MOVEMENT §4.2: the agent, beside guard <i> and not before him, breaks his neck (`Chokehold.snap`); returns when it is over lay <i> <clip>                       guard <i> lies knocked out as <clip> (`club_ko_back_3`) leaves him, on the free cell nearest before the agent, his back to him: a bench for `tie` thing <n|e|s|w> <floor|table>        MOVEMENT §11.3 I6: a small thing (a stand-in) on the floor of the agent's cell, or on what stands that side of it pick_up                              the agent takes the thing of his cell and puts it in his pocket (`PickUp`); returns when it is over put <n|e|s|w> <floor|table>          the agent takes a small thing out of his pocket or his pack and puts it there (`PickUp.put`); returns when it is over use_device <kind> <n|e|s|w>          MOVEMENT §11.3 H6, H7: the agent takes a device (`DeviceScene.KINDS`) out, uses it that way and puts it away (`DeviceUse`); returns when it is over wall_button <n|e|s|w>                MOVEMENT §11.3 I1: a button (a stand-in) on that wall of the agent's cell control <kind> <n|e|s|w>             MOVEMENT §11.3 I2, I3, I4: a lever, a valve or a terminal (`ControlScene.KINDS`) on that side of the agent's cell; the one before it goes use_control                          the agent works it, and back the next time (`ControlUse`); returns when it is over lock <n|e|s|w>                       MOVEMENT §11.3 I5: a locked door on that wall of the agent's cell pick_lock                            the agent opens it with a wrench and a pick (`LockUse`); returns when it is over press                                the agent pushes the button in his cell (`WallPress`); returns when it is over tie <i>                              MOVEMENT §4.2: the agent, beside guard <i> who lies knocked out, ties his wrists and ankles (`ZipTies`); returns when it is over search <i>                           MOVEMENT §11.3 I5: the agent, beside guard <i> who lies knocked out or dead, searches him (`BodySearch`); returns when it is over cover_dump <file>                    writes what covers who stands in each GU of the map (`Room.cover_at`), as JSON (`ScenarioSteps.scenario_cover_dump`) walk <x,y>                           MOVEMENT MV-4: the agent walks to a cell the way a tap orders it (`Room.scenario_walk_agent`: the real path, the AP spent); fails when the cell is unreachable or the AP is short turn <x,y>                           the FIRST tap on a destination: the idle agent turns toward the cell (no move) click <left|right> <x,y>             the mouse button pressed and let go over a cell, through the game's own input, as a player's key <action>                         the key bound to an input action (`ui_grenade_mode`, `ui_weapon_pistol`, `ui_accept`), pressed the same way menu <row>                           a row of the context menu that is up, clicked where it is drawn (`look`, `grenade`, `weapon`, `pistol`... of `AgentMenuController`; `action`, `second` of the shot's and the strike's; `cancel`); fails when no such row is up dress <uniform|black>                the Agent in that dress at once, with no card over him (`key ui_dress` changes it as a player does) actor_bench <agent|agent_*> <n>     dev viability test: n live rigs of the shipped agent or a Tripo Agent on the board, lit its way (`ActorViabilityBench`), draw calls printed after 30 frames quit                                end the process (the harness waits on it) EVERY STEP IS ON THE TIMELINE as `scenario.step`, which is what lets one analyzer cut windows out of a scripted run and a hand run the same way. ⚠️ LOUD ON A BAD SCENARIO. `parse()` rejects the WHOLE scenario on the first bad step rather than skipping it. A skipped `zoom` would leave every later window measuring the previous zoom under a mark that names a different one — a table that is wrong and looks right. TEL-06b adds the action steps (aim, confirm, end turn) once the analyzer exists.

**Constants / tuning**
- `ARITY` = `{ "framing": 1, "zoom": 1, "centre": 1, "wait": 1, "frames": 1, "mark": -1, "window": 1, "capture": 1, "detonate": 1, "quit": 0, "probe": 1, "alloc": 2, "capture_at": 3, "throw": 2, "aim": 1, "aim_cancel": 0, "canvas_check": 1, "probe_store": 1, "guard_back": 1, "guard_front": 1, "guard_face": 2, "guard_state": 2, "guard_lean": 2, "swing": 1, "strike": 1, "strike_super": 1, "choke": 1, "snap": 1, "tie": 1, "search": 1, "wall_button": 1, "press": 0, "thing": 2, "put": 2, "use_device": 2, "control": 2, "use_control": 0, "lock": 1, "pick_lock": 0, "pick_up": 0, "lay": 2, "shoot": 1, "shoot_aimed": 1, "weapon": 1, "attach": 1, "shot_aim": 1, "shot_cancel": 0, "draw": 1, "stance": 1, "trigger": 0, "reload": 0, "save_restore": 0, "perspective": 1, "relight": 0, "view_mode": 1, "container_stats": 1, "gfx_census": 1, "gpu_alloc": 1, "passages": 1, "mirror_check": 1, "ground_check": 1, "pick_check": 1, "world_check": 1, "occ_bench": 3, "place_guard": 2, "walk": 1, "turn": 1, "click": 2, "key": 1, "menu": 1, "posture": 1, "dress": 1, "cover_dump": 1, "actor_bench": 2, "decal_wall": 2, "skylight_hit": 0, "roof_gravity": 0, "flood": 1, "struct_audit": 0, "struct_cut": 0, "alert_reset": 0, "new_turn": 0, "end_turn": 0, "profile": -1, "hud": 1, "frame": -1, "frame_check": 1, "still": -1, "shake": 1, "rail": 1, "take": 1, }`
- `CELL_TOKENS` = `{"throw": [2], "aim": [1], "centre": [1], "place_guard": [2], "walk": [1], "turn": [1], "click": [2], "decal_wall": [2], "occ_bench": [1, 2]}`
- `FRAME_MODES` = `["wide", "detail", "close", "fit"]`
- `VIEWS` = `["N", "E", "S", "W"]`
- `DeviceSceneRef` = `preload("res://godot/scripts/geometry/device_scene.gd")`
- `ControlSceneRef` = `preload("res://godot/scripts/geometry/control_scene.gd")`
- `ActorViabilityBenchRef` = `preload("res://godot/scripts/debug/actor_viability_bench.gd")`
- `ScenarioDrawRef` = `preload("res://godot/scripts/systems/scenario_draw.gd")`
- `VIEW_MODES` = `["dev", "light", "heat", "numbers", "ruler", "layout"]`
- `FRAMINGS` = `["portrait", "landscape", "desktop"]`
- `ALLOC_KINDS` = `["objects", "packed", "bytes"]`
- `BEAT_TOKEN_PATTERN` = `"^[A-Za-z0-9_]+$"`

**Public API**
- `func run(room: Node, steps: Array) -> void:`

---

### `secondary_tables.gd`

`class_name SecondaryTables` · extends `RefCounted` · 68 lines

`godot/scripts/systems/secondary_tables.gd`

> SecondaryTables — gives every SECONDARY material (`MaterialRows`, `inherits`) its primary's entry in the behaviour tables keyed by material id, once at boot (`Registries._ready`). Kept apart from `MaterialRows` so the row reader depends on no render or destruction class.

**Constants / tuning**
- `MaterialRowsRef` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `RubblePresetsRef` = `preload("res://godot/scripts/systems/destruction/rubble_presets.gd")`
- `ShotPunchTableRef` = `preload("res://godot/scripts/systems/destruction/shot_punch_table.gd")`
- `SoftSheetPresetsRef` = `preload("res://godot/scripts/systems/destruction/soft_sheet_presets.gd")`
- `Board3DLiveRef` = `preload("res://godot/scripts/geometry/board3d_live.gd")`

---

### `slot_def.gd`

`class_name SlotDef` · 51 lines

`godot/scripts/systems/slot_def.gd`

> SlotDef — a SLOT: the visual container a prop model has to fit (`ACTOR` D66, PROP_PIPELINE_PLAN §1). A model does not define gameplay, a slot does: the footprint, the box it may fill, the cover it gives, how it breaks (its mesh tier), the budgets it must respect and which kinds of material it may be made of. Any number of models fill one slot (`PropDef.slot`); a map may place "the slot" (the registry picks a model) or one model by id. `props/slots/<id>.json`, two tiers like every registry.

**Constants / tuning**
- `JsonFileRef` = `preload("res://godot/scripts/systems/json_file.gd")`

**Public vars**
- `var id: String = ""`
- `var footprint_gus: Array[Vector2i] = [Vector2i.ZERO]`
- `var max_size: Vector3 = Vector3.ONE`
- `var mesh_tier: int = 4`
- `var gameplay: Dictionary = {"cover": "none", "destructible": false}`
- `var default_model: String = ""`
- `var generic_material: String = "generic"`
- `var max_triangles: int = 4000`
- `var max_surfaces: int = 4`
- `var max_claims: int = 1500`
- `var max_materials: int = 4`
- `var allowed_families: Array[String] = []`

---

### `stone_pattern.gd`

`class_name StonePattern` · extends `"res://godot/scripts/systems/material_registry.gd".PatternAlgorithm` · 30 lines

`godot/scripts/systems/stone_pattern.gd`

> StonePattern — Granular per-voxel jitter Simulates natural surface granularity; grainy texture with high-frequency variation

**Public API**
- `func shade(voxel_xy: Vector2i, _face: int, seed_val: int) -> float:`

---

### `surface_rules.gd`

`class_name SurfaceRules` · extends `RefCounted` · 103 lines

`godot/scripts/systems/surface_rules.gd`

> SurfaceRules — which floor marks (patches) may lie on which floors (R3D-SURFACES, 2026-10-06; `docs/systems/SURFACES_CATALOG.md` §3). A floor material declares `tags` out of a CLOSED vocabulary, a patch kind declares `requires` (ALL of these tags on the floor) and `forbids` (ANY of these on the floor means no), all in `res://surfaces/rules.json`. Co-existence is the default; exclusivity is a `forbids` entry ("no leaf in the desert" = `leaf` forbids `arid`). A tag outside the vocabulary and a kind with no rule are loud errors (B6), never a silent pass.

**Constants / tuning**
- `PATH` = `"res://surfaces/rules.json"`

---

### `telemetry.gd`

extends `Node` · 298 lines

`godot/scripts/systems/telemetry.gd`

> Telemetry — the one timeline every diagnostic run writes into. TEL-01 (DEVICE_DIAGNOSTICS_MASTER_PLAN §14). Autoload singleton, registered as `Telemetry` after `DevFlags` (which arms it) and `VersionInfo` (which it reports). WHY THIS EXISTS The device track lost sessions to numbers read without their context. DIAG-15 tied a ×6.6 jump in draw calls to a grenade throw because the log held the counters and nothing else; DIAG-16 found the jump came with a change of framing and zoom that no line recorded (plan §10.16). A counter is only comparable with the view, the command and the phase it was read under, so each of those becomes an EVENT on one clock here, and "what happened when the counter moved" becomes a join instead of a guess. THE RECORD — every event carries, in this order: seq   per-session sequence number. logcat drops lines under load (plan §5), so a gap in `seq` is a dropped line — counted, never silently absent. f     `Engine.get_process_frames()` t_us  `Time.get_ticks_usec()` — the clock `FrameSplit` and the frame probe read, so their windows join against events exactly. kind  `<channel>.<name>` — `input.tap`, `view.framing`, `frame.window` ... ...   the event's own fields. TWO SINKS, because neither is enough alone: - logcat: `[TEL] <seq> <f> <t_us> <kind> k=v ...` — lands in the capture `device_run.py` already takes, but is lossy under load. - a JSONL file, one record per line — lossless. On Android it goes to the app's EXTERNAL files dir (where `DevFlags` already reads its overrides from, and `adb pull` reaches without a debuggable build); elsewhere to `user://`. If it cannot be opened the run says so and continues on logcat alone. FLAGS (through `DevFlags`, so every one of them reaches a release APK): TELEMETRY=1        arm it. Disarmed, every call costs one bool test. TEL_CHANNELS=a,b   only these channels (default: all). `session` always. TEL_FILE=0         no file sink. TEL_LOGCAT=0       no logcat lines (the file only). ⚠️ PRICED, NOT FREE. `stats()` reports the events written, their bytes and the microseconds spent writing them. §14.2 #4 requires that cost to be measured on the Moto before a telemetry-on number is quoted beside a telemetry-off one.

**Constants / tuning**
- `FILE_DIR_NAME` = `"telemetry"`
- `FLUSH_INTERVAL_USEC` = `500_000`

**Public vars**
- `var enabled: bool = false`

**Public API**
- `func start(channels: PackedStringArray, sink_path: String, to_logcat: bool) -> void:`
- `func stop() -> void:`
- `func wants(kind: String) -> bool:`
- `func event(kind: String, fields: Dictionary = {}) -> void:`
- `func count(counter: String, amount: int = 1) -> void:`
- `func take_counters() -> Dictionary:`
- `func stats() -> Dictionary:`
- `func file_path() -> String:`
- `func session_fields() -> Dictionary:`

---

### `texture_resolver.gd`

`class_name TextureResolver` · 259 lines

`godot/scripts/systems/texture_resolver.gd`

> Texture Resolver — Fallback chain for baked facade sources Part of BAKING_MASTER_PLAN: §4.2 TextureResolver The texture contract: ASSETS/ART_SPECIFICATIONS.md (the baking era's: docs/history/TEXTURE_CATALOG.md)

**Constants / tuning**
- `MAX_FILE_SIZE_BYTES` = `10 * 1024 * 1024`
- `EMBLEM_MIN_SIDE` = `16`
- `EMBLEM_MAX_SIDE` = `1024`

**Public vars**
- `var tex_user_dir: String = "user://textures/"`
- `var tex_default_dir: String = "res://ASSETS/materials/"`
- `var log_lines: PackedStringArray = []`

**Public API**
- `func resolve(texture_id: String, material_folder: String = "") -> ResolvedTexture:`
- `func get_log() -> PackedStringArray:`
- `func get_log_string() -> String:`

---

### `tic_system.gd`

`class_name TicSystem` · 124 lines

`godot/scripts/systems/tic_system.gd`

**Constants / tuning**
- `STATE_MULTIPLIER` = `{ "patrol":     0.55, "suspicious": 1.60, "search":      0.80, "alert":      2.00, "chase":      2.80, }`
- `DETECTION_GAIN_PER_TIC` = `0.4`
- `HEARING_RADIUS` = `2`

---

### `turn_manager.gd`

`class_name TacticalTurnManager` · extends `Node` · 66 lines

`godot/scripts/systems/turn_manager.gd`

**Signals**
- `signal ap_changed(current_ap: int, max_ap: int)`
- `signal enemy_phase_started`
- `signal player_turn_started`

**Public vars**
- `var max_ap: int = 2`
- `var move_points_per_ap: int = 3`
- `var current_ap: int`
- `var is_enemy_phase: bool = false`

**Public API**
- `func reset_player_turn() -> void:`
- `func end_turn() -> void:`
- `func finish_enemy_phase() -> void:`
- `func get_max_move_points() -> int:`
- `func spend_for_path_cost(path_cost: int) -> bool:`
- `func consume_ap(amount: int) -> void:`
- `func path_cost_to_ap(path_cost: int) -> int:`

---

### `version_info.gd`

extends `Node` · 54 lines

`godot/scripts/systems/version_info.gd`

> VersionInfo — Single source of truth for game version Reads VERSION file at startup and exposes version components. Autoload singleton: automatically initialized at engine boot.

**Public vars**
- `var version_string: String = "0.0.0-unknown"`
- `var major: int = 0`
- `var minor: int = 0`
- `var patch: int = 0`

---

### `view_context.gd`

`class_name ViewContext` · extends `RefCounted` · 100 lines

`godot/scripts/systems/view_context.gd`

> ViewContext — what the screen was showing when a number was read. TEL-03 (DEVICE_DIAGNOSTICS_MASTER_PLAN §14). DIAG-16 (§10.16) measured one untouched board at 4 209 draw calls and at 49 688: the same scene and the same nodes, at two zooms. A frame-probe count means nothing without the view it was read under, so the frame probe and the telemetry timeline both take it from here. Pure reads, no state. The caller hands over everything it owns: the visual grid offset arrives as a parameter (architecture rule 2), and the cell-to-screen mapping arrives as Room's own inverse of `_screen_to_tile()` rather than being copied here. ⚠️ TWO COSTS, ON PURPOSE. `read()` is a handful of property reads and is safe once per probe window. `count_visible_cells()` walks every floor cell near the screen — thousands at the pinch minimum — so the caller caches it per view and recounts only when the view changed. A probe that recounted every window would put its own spike into the frames it reports.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `SCAN_MARGIN_CELLS` = `2`

---

### `vox_model.gd`

`class_name VoxModel` · extends `RefCounted` · 161 lines

`godot/scripts/systems/vox_model.gd`

> VoxModel — a MagicaVoxel `.vox` file, parsed. PURE data in, data out; every read is bounds-checked and every count is capped, so a truncated, hostile or simply odd file ends in `error`, never a crash, a hang or a huge allocation (PROP_PIPELINE_PLAN PP4, D69). The format (little endian): "VOX " + version, then a MAIN chunk whose children are chunks `id(4) content_size(4) children_size(4)` + content + children. We read SIZE (x, y, z), XYZI (n, then n x (x, y, z, colour index)) and RGBA (256 colours); everything else (the scene graph of newer files, materials, layers) is skipped. ONLY THE FIRST MODEL of a file is read. Axes are MagicaVoxel's: z is UP. A colour index is 1..255 and maps to `palette[index - 1]`.

**Constants / tuning**
- `MAX_DIM` = `256`
- `MAX_VOXELS` = `200000`

**Public vars**
- `var size: Vector3i = Vector3i.ZERO`
- `var voxels: Array[Vector4i] = []`
- `var palette: PackedColorArray = PackedColorArray()`
- `var error: String = ""`

**Public API**
- `func is_ok() -> bool:`

---

### `vox_prop_builder.gd`

`class_name VoxPropBuilder` · 55 lines

`godot/scripts/systems/vox_prop_builder.gd`

> VoxPropBuilder — a parsed `.vox` model into the cells of a destructible prop. PURE. PROP_PIPELINE_PLAN PP4. Steps, in order: SCALE (each source voxel becomes `scale`^3 board voxels; the target is the board voxel, 1/8 GU), MATERIAL (each palette index resolves to a registry material id through `material_of`), HOLLOW (keep only voxels with an empty 6-neighbour, like the crate's shell: a 16^3 model is ~1 200 claims, not 4 096), CENTRE (the model stands on the floor, centred on the footprint area). The result is grouped by material: one entry per material, each a list of cells in footprint-local voxel coordinates (x, y horizontal, z UP = the board level above the floor), because the store holds one material per container.

---

### `voxel_fire.gd`

extends `RefCounted` · 86 lines

`godot/scripts/systems/voxel_fire.gd`

> VoxelFire — a fire that lives on the VOXELS themselves, outside any blast's plan (M6, Director 2026-10-19: lava sets flammable voxels alight). The M3 fire is a blast's own plan (embers, char and consumption decided at the detonation). This is the small standalone one a liquid can start: a voxel that touches lava with `flammability` > 0 CATCHES, burns `burn_turns` liquid turns, and a burning voxel passes the fire to the flammable voxel beside it (the six neighbours) when that neighbour's flammability reaches `spread_min`, by a deterministic hash roll (`spread_chance`), never `randf()`. When its turns are up a voxel is either CONSUMED (the material's `burn_consumption` reaches `consume_min`: cardboard, cloth, carpet) or CHARRED (wood and plywood keep their body, blackened). Pure: the room hands it the lookups (`flammability_at`, `consumption_at`) and applies what `advance` returns, the way `LiquidCorrosion` works. `max_burning` caps the cost of a spreading fire (a fire is cheap per voxel, but a whole warehouse of crates is not free on the Moto).

**Constants / tuning**
- `NEIGHBOURS` = `[Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]`

**Public vars**
- `var burn_turns: int = 2`
- `var spread_min: float = 0.8`
- `var spread_chance: float = 0.6`
- `var consume_min: float = 0.5`
- `var max_burning: int = 256`

**Public API**
- `func reset() -> void:`
- `func burning_count() -> int:`
- `func is_burning(key: Vector3i) -> bool:`
- `func ignite(key: Vector3i) -> bool:`
- `func advance(flammability_at: Callable, consumption_at: Callable) -> Dictionary:`

---

### `voxel_store.gd`

`class_name VoxelStore` · extends `RefCounted` · 874 lines

`godot/scripts/systems/voxel_store.gd`

> VoxelStore — the packed voxel store, THE writer and the only place voxel state lives. RENDER3D R3D-1b (`RENDER3D_MASTER_PLAN` §4) built this as a SHADOW beside the `Voxel` objects: every claim's state in flat per-voxel arrays, contiguous per container, plus a derived dense grid that answers "is this cell occupied, and by which claim". R3D-1c moved every reader onto it, one subsystem at a time, gated against the objects. R3D-1d removed the objects. `Voxel` is now a thin wrapper (`claim: int` + this store) — it holds no state of its own, so there is nothing left to mirror. `set_damage()` / `set_visible()` below ARE the write seam; `Voxel.set_damage()` / `set_visible()` just forward to them and record dirty bookkeeping. Built from the registries after every board build (`Room._rebuild_voxel_store()`). `BoardProbe.write_store()` dumps it for `board_probe.py gate`. A CLAIM is one `Voxel` in one container. PLAYGROUND holds 216 104 claims in 215 432 cells: where two slices of one GU meet at a corner, both claim the cell, and under a blast their states diverge (R3D-1a). The store keeps both, exactly as the objects do. THE ARRAYS, per claim, in container order (slices, slabs, junction columns — the prediction WALK's order): state  bit 0 visible · bits 1-2 damage · bit 3 blast · bits 4-6 carved side (`BoardProbe`'s packing) aux    variant (low nibble) · substrate (high nibble) mat    index into `material_ids`, band-resolved on a slice, the override on a column xyz    grid x, grid y, level THE DERIVED GRID, per cell of the padded bounds (2 cells and 2 levels of air on every side, as R3D-1a measured it, so a reader's ±1/±2 neighbour read needs no bounds check): occ    1 when ANY claim of the cell is visible owner  the first visible claim, else the first claim, else -1 A cell more than one claim holds is listed in `_multi`, so a write can recompute it. FINDING A CLAIM FROM A VOXEL costs no field on `Voxel`. Each container's voxels are laid out in a regular box — level, then y, then x — so the claim is the container's offset plus arithmetic on the voxel's own cell. That is VERIFIED for every voxel when the store is built; a container whose order breaks it gets a lookup table instead, and is counted, so the arithmetic is never trusted blind.

**Constants / tuning**
- `PAD` = `2`
- `KIND_SLICE` = `0`
- `KIND_SLAB` = `1`
- `KIND_COLUMN` = `2`
- `KIND_PROP` = `3`
- `GEOM_STRIDE` = `7`
- `CELL_STRIDE` = `4`
- `PANE_HORIZONTAL` = `5`

**Public vars**
- `var claims: int = 0`
- `var state := PackedByteArray()`
- `var aux := PackedByteArray()`
- `var mat := PackedByteArray()`
- `var xyz := PackedInt32Array()`
- `var pane := PackedByteArray()`
- `var material_ids := PackedStringArray()`
- `var walk_cache: Dictionary = {}`
- `var gone_claims: Dictionary = {}`
- `var x0: int = 0`
- `var y0: int = 0`
- `var l0: int = 0`
- `var w: int = 0`
- `var h: int = 0`
- `var nl: int = 0`
- `var plane: int = 0`
- `var occ := PackedByteArray()`
- `var owner := PackedInt32Array()`
- `var container_ids := PackedStringArray()`
- `var containers: Array = []`
- `var claim_container := PackedInt32Array()`
- `var dirty_bits := PackedByteArray()`
- `var container_kinds := PackedByteArray()`
- `var writes_mirrored: int = 0`
- `var writes_unknown_container: int = 0`
- `var writes_misplaced: int = 0`
- `var build_ms: float = 0.0`

**Public API**
- `func last_claim_at(x: int, y: int, level: int) -> int:`
- `func distinct_cells() -> int:`
- `func make_voxel(claim: int, container: Object) -> Voxel:`
- `func container_of(claim: int) -> Object:`
- `func voxel_of(claim: int) -> Voxel:`
- `func cell_index(x: int, y: int, level: int) -> int:`
- `func has_cell(x: int, y: int, level: int) -> bool:`
- `func has_solid(x: int, y: int, level: int) -> bool:`
- `func claim_of(v: Voxel) -> int:`
- `func mirror(v: Voxel) -> void:`
- `func set_visible(claim: int, v: bool) -> bool:`
- `func set_damage(claim: int, new_state: int, from_blast: bool, carved_side: int, variant: int, substrate: int) -> bool:`
- `func grid_mismatches() -> int:`
- `func occupancy_dict(predict_destroyed: Dictionary = {}) -> Dictionary:`
- `func occupancy_live(changes: Array[Vector3i]) -> Dictionary:`
- `func occupancy_live_erasing(predict: Dictionary, changes: Array[Vector3i], erased: Array[Vector3i]) -> Dictionary:`
- `func occupancy_live_after(gone: Dictionary) -> Dictionary:`
- `func occupancy_after_begin() -> Dictionary:`
- `func occupancy_after_step(cursor: Dictionary, deadline_usec: int) -> bool:`
- `func occupancy_after_finish(cursor: Dictionary, gone: Dictionary) -> Dictionary:`
- `func occupancy_dict_after(gone: Dictionary) -> Dictionary:`
- `func glass_pane_face_at(x: int, y: int, level: int) -> int:`
- `func pane_byte_owning(x: int, y: int, level: int) -> int:`
- `func has_glass_pane(x: int, y: int, level: int) -> bool:`
- `func container_count() -> int:`
- `func container_claims(ci: int) -> Vector2i:`
- `func irregular_containers() -> int:`
- `func multi_cells() -> int:`
- `func bytes() -> int:`

---

### `wood_pattern.gd`

`class_name WoodPattern` · extends `"res://godot/scripts/systems/material_registry.gd".PatternAlgorithm` · 32 lines

`godot/scripts/systems/wood_pattern.gd`

> WoodPattern — Columnar periodic grooves Simulates wood grain with vertical groove directionality

**Public API**
- `func shade(voxel_xy: Vector2i, _face: int, seed_val: int) -> float:`

---

### `world_render_scale.gd`

extends `Node` · 172 lines

`godot/scripts/systems/world_render_scale.gd`

> WorldRenderScale — the world renders below the screen's resolution; the HUD does not. TEL-UI-02 (DEVICE_DIAGNOSTICS_MASTER_PLAN §13 Q9). Director, 2026-09-14: *"Pode seguir com o TEL-UI-02, escala 0,75"*. DIAG-17 (§10.17.4) measured pixel fill at 36–47 ms of the Moto's GPU frame at every zoom, and rendering the whole 2D at the canvas size took the idle frame 60 → 23.8 ms — but that instrument also upscaled the HUD. This renders only the WORLD at a fraction of the screen's pixels. HOW — the world is drawn once, by a SubViewport, and never by the root viewport: - The SubViewport SHARES the root's World2D. No world node moves in the tree: `get_viewport()` still answers the root, and input picking (`_screen_to_tile()`, which reads the root's canvas transform) is untouched. - Its canvas transform is the root's (the camera's), scaled to its own pixels, and copied on `RenderingServer.frame_pre_draw` so it never lags the camera a frame. - Its texture is shown by a TextureRect in a CanvasLayer at layer -1, beneath the fog and the HUD. - The root viewport's `canvas_cull_mask` keeps ONLY `MAIN_BIT`, which every CanvasItem inside one of the root's CanvasLayers carries (added as it enters the tree). So the root draws the HUD, the fog and the scaled world — and not the world a second time. PROVEN before it was wired — a standalone spike on this engine build, desktop, real captures (2026-09-14): world content on the same pixel with the scale on and off, a HUD rect's pixel box identical, and with the displayed texture hidden the root viewport held ZERO world pixels. The root had really stopped drawing the world. ⚠️ EACH AXIS HAS ITS OWN SCALE. The spike scaled both axes by the width's ratio; rounding the SubViewport's height to whole pixels made the vertical ratio differ by 0.16%, and world content drifted ~1.5 px down the screen. Each axis is scaled by its own pixel ratio here, so a world point maps onto the display rect exactly. At 1.0 the mechanism is OFF — no SubViewport exists and the cull mask is every bit — so D (§13 Q8) is the unscaled path itself, not a 1.0 copy of this one. Shaders that read the screen (`glass_pane`, the explosion flash) are world nodes, so they read the SubViewport's own screen: the world, as before. `vision_fog` reads only SCREEN_UV and stays in the root, drawn over the scaled world.

**Constants / tuning**
- `MAIN_BIT` = `1 << 31`
- `EVERY_BIT` = `0xFFFFFFFF`
- `MIN_SCALE` = `0.25`

**Public API**
- `func current_scale() -> float:`
- `func is_active() -> bool:`
- `func viewport_rid() -> RID:`
- `func set_measure(enabled: bool) -> void:`
- `func apply(scale: float) -> void:`

---

## tools/

### `actor_decisions_selftest.gd`

extends `SceneTree` · 165 lines

`godot/scripts/tools/actor_decisions_selftest.gd`

> actor_decisions_selftest — R3D-ACTORS: what `ActorPose` decides for the live mesh, and how `ActorMesh3D` turns a facing into a yaw. The rendering is checked by capture; this pins the decisions a capture cannot see: the one-time `throw_released` (a release that never fires hangs `execute_grenade_throw()`), the cancel firing nothing, D44's reduction of a diagonal, the names the rig has no action for being refused, and the rig's front being its local -Z.

**Constants / tuning**
- `ActorPoseRef` = `preload("res://godot/scripts/agents/actor_pose.gd")`
- `ActorMesh3DRef` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`

---

### `agent_menu_selftest.gd`

extends `Node` · 309 lines

`godot/scripts/tools/agent_menu_selftest.gd`

> The Agent's menu (Director, 2026-12-28): what is in it where he is, what each row does, when it comes up, changes and goes, and that its box stays on the screen. Over the real menu, the real controllers of his shot and of his cover, and the real pose, on a stand-in room; the click itself is `Room._unhandled_input`'s (`COVER_LAB`'s take `menu`). A scene: its texts are the `Localization` autoload's.

**Constants / tuning**
- `Menu` = `preload("res://godot/scripts/world/controllers/agent_menu_controller.gd")`
- `Shots` = `preload("res://godot/scripts/world/controllers/agent_shot_controller.gd")`
- `Cover` = `preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")`
- `Query` = `preload("res://godot/scripts/world/cover_query.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `EAST` = `Vector2i(1, 0)`
- `WEST` = `Vector2i(-1, 0)`

---

### `as_he_is_selftest.gd`

extends `SceneTree` · 132 lines

`godot/scripts/tools/as_he_is_selftest.gd`

> The gestures made on his knee (`AsHeIs`, MOVEMENT §11.6 step 8), on the game sets themselves: both Agents, in the open and as near a cover as they kneel, take a small thing from the floor ahead and to his right, open a lock, push a button and work the wall's and the desk's controls. Each begins and ends in the pose he was in, his feet do not move, he never rises, his hands get there, his head stays out of the wall, nothing jumps. What he does not reach from there is refused, and the game has him get up for it.

**Constants / tuning**
- `Pick` = `preload("res://godot/scripts/geometry/pick_scene.gd")`
- `Lock` = `preload("res://godot/scripts/geometry/lock_scene.gd")`
- `ControlScene` = `preload("res://godot/scripts/geometry/control_scene.gd")`
- `Press` = `preload("res://godot/scripts/geometry/press_scene.gd")`
- `PackDraw` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `M` = `1.96`
- `WALL` = `0.306`
- `NEARER` = `0.054`
- `MET` = `0.003`
- `SLIDE` = `0.002`
- `JUMP` = `0.05`
- `REACHED` = `0.012`
- `RISES` = `0.065`
- `FACE` = `0.045`
- `JOINTS` = `["Hips", "Head", "RightArm", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]`
- `CONTROLS` = `{"lever_wall": [1.3, 0.0], "valve_wall": [1.3, 0.0], "lever_panel": [0.9, 0.19], "terminal": [0.9, 0.19]}`

---

### `blast_calculator_selftest.gd`

extends `SceneTree` · 2423 lines

`godot/scripts/tools/blast_calculator_selftest.gd`

> DESTRUCTION_MASTER_PLAN Part 3 — BlastCalculator selftest. Rodar: godot --headless --script res://godot/scripts/tools/blast_calculator_selftest.gd Synthetic fixtures only (SliceGenerator/SlabGenerator against a hand-built Edge list), same discipline as roof_slab_selftest.gd/slab_render_selftest.gd — no real map involved. Real-map end-to-end proof is the screenshot captures (the old `test_zone_menu` / `test_zone_detonate` capture actions, deleted 2026-11-11).

**Constants / tuning**
- `PickMathRef` = `preload("res://godot/scripts/geometry/pick_math.gd")`
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `BombDefClass` = `preload("res://godot/scripts/systems/destruction/bomb_def.gd")`
- `BombRegistryClass` = `preload("res://godot/scripts/systems/destruction/bomb_registry.gd")`
- `MaterialResistanceTableClass` = `preload("res://godot/scripts/systems/destruction/material_resistance_table.gd")`
- `VoxelClass` = `preload("res://godot/scripts/geometry/voxel.gd")`
- `PerspectiveMapperClass` = `preload("res://godot/scripts/world/utilities/perspective_mapper.gd")`
- `NE` = `Vector2i(0, -1)`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_flood_unobstructed_rings() -> void:`
- `func test_flood_stops_at_blocked_edge() -> void:`
- `func test_throw_line_clamp_range_and_walls() -> void:`
- `func test_throw_flies_over_props() -> void:`
- `func test_charred_soot_code() -> void:`
- `func test_prop_boundary_rings() -> void:`
- `func test_prop_shot_impact() -> void:`
- `func test_prop_pick_ray_box() -> void:`
- `func test_flood_capped_at_bomb_range() -> void:`
- `func test_affected_slice_on_source_gu_boundary() -> void:`
- `func test_deterministic_selection_is_stable() -> void:`
- `func test_deterministic_selection_differs_by_salt_and_container() -> void:`
- `func test_metal_container_produces_cracked_not_destroyed() -> void:`
- `func test_damage_tiers_are_mutually_exclusive() -> void:`
- `func test_wood_container_mostly_destroyed_at_ring_zero() -> void:`
- `func test_ring_beyond_range_untouched() -> void:`
- `func test_crater_core_solid_rim_ragged_beyond_intact() -> void:`
- `func test_crater_dents_rim_and_band_by_material() -> void:`
- `func test_bias_prefers_epicenter_facing_side() -> void:`
- `func test_no_bias_sentinel_keeps_hash_only_behavior() -> void:`
- `func test_cone_is_directional_not_radial() -> void:`
- `func test_cone_widens_with_distance() -> void:`
- `func test_cone_respects_range_and_half_angle() -> void:`
- `func test_cone_stops_at_blocked_edge() -> void:`
- `func test_flood_rings_stops_at_solid_block() -> void:`
- `func test_flood_cone_stops_at_solid_block() -> void:`
- `func test_cone_output_shape_matches_rings() -> void:`
- `func test_destroy_multiplier_scales_damage() -> void:`
- `func test_ring3_reached_but_zero_weighted() -> void:`
- `func test_vertical_falloff_identical_for_wall_and_roof() -> void:`
- `func test_roof_two_levels_same_ring_group() -> void:`
- `func test_crater_dent_varies_by_real_floor_material_wood_vs_concrete() -> void:`
- `func test_deep_layer_gate_blocks_floor_deep_level() -> void:`
- `func test_slab_pierce_multiplier_scales_destruction() -> void:`
- `func test_pellet_impacts_no_hard_range_cap() -> void:`
- `func test_pellet_impacts_count_matches_projectile_count() -> void:`
- `func test_pellet_does_not_detour_around_narrow_obstacle() -> void:`
- `func test_point_impact_marks_only_the_impact_voxel() -> void:`
- `func test_point_impact_side_follows_the_shooters_gu() -> void:`
- `func test_point_impact_neighbour_ladder() -> void:`
- `func test_point_impact_cascades_only_on_full_destroy() -> void:`
- `func test_point_impact_never_re_marks_an_existing_hole() -> void:`
- `func test_punch_coefficient_ordering() -> void:`
- `func test_cone_spread_is_a_disc_not_a_line() -> void:`
- `func test_no_shipped_weapon_reaches_the_cascade() -> void:`
- `func test_line_impact_is_straight_and_measures_distance() -> void:`
- `func test_line_passes_through_glass_and_hits_what_is_behind() -> void:`
- `func test_aim_offset_steers_the_shot_off_axis() -> void:`
- `func test_pellet_selection_is_deterministic() -> void:`
- `func test_carved_side_faces_the_blast() -> void:`
- `func test_carved_side_survives_rotation() -> void:`
- `func test_crater_crack_absent_without_weights() -> void:`
- `func test_crater_crack_bands_and_severity_ladder() -> void:`
- `func test_crater_crack_follows_crack_factor_and_respects_d32_6() -> void:`
- `func test_soft_materials_never_take_a_mark() -> void:`

---

### `blast_purity_selftest.gd`

extends `SceneTree` · 675 lines

`godot/scripts/tools/blast_purity_selftest.gd`

> Prediction-layer selftest (PREDICTION_MASTER_PLAN Tasks 2-6, 2026-08-09). Purity and determinism (P-PURE, P-DELTA), frame-slicing and cancellation (P-SLICE), and the cache's sweep/invalidation behaviour (P-CACHE). Rodar: python3 tools/persistent/run_selftests.py --only blast_purity This is the test §11.4 calls "the test that makes the whole plan safe": it asserts that computing a detonation changes NOTHING about the world, so a prediction that is computed and thrown away costs nothing but the time. **Task 3 widened its subject from the two mutators to the whole pass.** It opened running a hand-written mirror of `build_plan()`'s damage phase, because `build_plan()` itself still committed and would have defeated a purity test outright. Now that P-DELTA made the builder pure, the mirror is gone and every test below runs the REAL `DetonationPlanBuilder.build_plan()` — which is both a stronger claim (the whole 170 ms pipeline is pure, not just its damage step) and one fewer copy of the pipeline free to drift out of sync with the original. Why it lives in its own file rather than inside blast_calculator_selftest.gd: that suite is Task 2's REGRESSION NET — its ~20 direct calls to the mutating `apply_*` functions pin today's behaviour, and the task's own gate is that it passes with **zero edits**. Adding to it would have compromised the one piece of evidence the refactor rests on. Everything here runs against the REAL PLAYGROUND map and the REAL frag grenade, not a synthetic patch — CLAUDE.md's own standing lesson (a floor-dent feature that passed its fixture with 69 dents and produced ZERO on the real map). Test 3 exists specifically to make a silently-inert simulate impossible to mistake for a clean one. RED-BEFORE-GREEN, recorded because a purity test that has never failed proves nothing. With one `voxel.set_damage(...)` added inside `BlastCalculator.damage_entry()` — the smallest edit that makes BOTH simulate functions impure at once — this run came back: ✗ 167 voxel(s) changed state during build_plan() (e.g. (7, 11) level 0: [0, false, 0, 0, 0, true, false] -> [2, true, 0, 0, 0, false, true]) ✗ 3 container(s) had their dirty_count moved by build_plan() RESULT: 6 PASS, 2 FAIL Note what stayed green under that break, because it is the reason test 1 has to exist separately: determinism (2) and the tier census (3) both still passed, and test 4 still reported every entry landing correctly — it merely counted 167 no-ops instead of 0. An impure builder is invisible to every check here except this one.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`
- `BombRegistryClass` = `preload("res://godot/scripts/systems/destruction/bomb_registry.gd")`
- `WallEdgeDataClass` = `preload("res://godot/scripts/world/wall_edge_data.gd")`
- `BUDGET_MS` = `4.0`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_1_simulate_writes_nothing(before: Dictionary, after: Dictionary) -> void:`
- `func test_2_simulate_is_deterministic(da: WorldDelta, db: WorldDelta) -> void:`
- `func test_3_the_delta_is_not_empty_on_the_real_map(wd: WorldDelta) -> void:`
- `func test_4_commit_realises_the_delta(wd: WorldDelta, edge_registry, slab_registry) -> void:`
- `func test_5_sliced_build_matches_one_shot(one_shot: WorldDelta, bomb_def, source_gu: Vector2i, ctx: Dictionary) -> void:`
- `func test_6_cancellation_leaves_nothing_behind(bomb_def, source_gu: Vector2i, ctx: Dictionary, edge_registry, slab_registry) -> void:`
- `func test_7_cursor_sweep_and_invalidation(bomb_def, ctx: Dictionary, gus: Array) -> void:`
- `func test_8_scorch_is_a_proposal_until_commit(wd: WorldDelta, room) -> void:`

---

### `board_look_selftest.gd`

extends `SceneTree` · 81 lines

`godot/scripts/tools/board_look_selftest.gd`

**Constants / tuning**
- `BOARD_PATH` = `"res://godot/scripts/geometry/board3d_live.gd"`

---

### `board_probe_selftest.gd`

extends `SceneTree` · 203 lines

`godot/scripts/tools/board_probe_selftest.gd`

> RENDER3D R3D-0 Test: the BoardProbe dump format. Run: python3 tools/persistent/run_selftests.py --only board_probe WHAT THIS PINS — the writer half. The comparison lives in `tools/persistent/board_probe.py diff` and is proven on the real path (the gate's control: a grenade must move the dump). This pins that the writer puts each fact where that tool reads it, and that nothing else moves: 1. Two dumps of an unchanged world are the same bytes. 2. One damaged voxel changes exactly one line — its container's — and the four state bytes of that voxel decode to the damage written, while every other voxel's bytes stay put (assert identity, not absence). 3. A banded slice carries its material PER VOXEL: the band's level reads the band's material, the level beside it reads the base. 4. One plane texel changes exactly one line — that level's `P` record. 5. A value a byte cannot hold aborts the write loudly and leaves no file. A wrapped byte would match a voxel it does not match.

**Constants / tuning**
- `BoardProbeClass` = `preload("res://godot/scripts/systems/board_probe.gd")`
- `OUT_DIR` = `"user://board_probe_selftest"`
- `BAND_LEVEL_REL` = `1`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_repeatable(fixture: Dictionary, dump_a: String) -> void:`
- `func test_one_damage_moves_one_line(fixture: Dictionary, dump_a: String) -> String:`
- `func test_banded_material_per_voxel(dump_a: String) -> void:`
- `func test_plane_texel_moves_its_line(fixture: Dictionary, dump_c: String) -> void:`
- `func test_out_of_range_aborts(fixture: Dictionary) -> void:`

---

### `capture_framer_selftest.gd`

extends `SceneTree` · 62 lines

`godot/scripts/tools/capture_framer_selftest.gd`

> CAPTURE_RAILS CR-2 — `CaptureFramer`: for the four views and the shapes a capture frames (a box, a point grown to the detail box, a whole 18 x 36 segment, PLAYGROUND's 44 x 22 with its ring), every corner lands on the canvas with the requested margin, the target fills the frame on its tighter axis, and the zoom a segment needs is below the gameplay floor (0.20) — the measurement that made the capture range necessary (§6.2). The REAL camera's agreement is `frame_check` in a boot, not this test.

**Constants / tuning**
- `F` = `preload("res://godot/scripts/systems/capture/capture_framer.gd")`
- `PROFILES` = `preload("res://godot/scripts/systems/capture/capture_profiles.gd")`
- `CANVAS` = `Vector2(1280, 720)`
- `PX` = `181.019`

---

### `carry_pose.gd`

extends `SceneTree` · 464 lines

`godot/scripts/tools/carry_pose.gd`

> carry_pose — the casual carries of the guards on patrol (MOVEMENT §11.6 step 11, ENEMIES §5a; 2026-12-18): solved in code, written as pose files. A carry is where the gun goes against the body (`CARRIES`: its barrel, its sights, the right wrist from the right shoulder) and whether the left hand stays on it. HOW each hand holds the gun is not invented here: it is read off the last stop (the aim) of that weapon's own draw, the grip the Director approved, fingers included. The arms are then solved (`TripoPoseKit.solve_arm`) and the result is a pose file like any he poses by hand (`TripoFigure.POSE_FILE`, `poses/<figure>/carry_<id>.json`, the gun in `props`); a file with `"hand": true` is his and is never written over. `tripo_game_clips.gd` then takes the files into the game set; `ActorMesh3D` lays them over the idle and the walk. Godot --headless --path . --script godot/scripts/tools/carry_pose.gd                      writes the files Godot --path . --script godot/scripts/tools/carry_pose.gd -- --sheet <png> [--only <part of an id>] [--dry]  and draws each from the game's four views ... --fixed-fps 30 --script ... -- --film <folder>    the passages between the holds, one .jpg a frame

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `Seq` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `Carry` = `preload("res://godot/scripts/geometry/actor_carry_pose3d.gd")`
- `Raise` = `preload("res://godot/scripts/geometry/actor_raise_pose3d.gd")`
- `Mesh3D` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `HOLDS` = `{ "two_low": {"barrel": Vector3(0.70, -0.62, 0.35), "sights": Vector3(0.45, 0.75, 0.45), "wrist": Vector3(0.03, -0.15, 0.13), "pole": Vector3(-0.8, -1.0, -0.3), "pole_left": Vector3(-0.2, -1.0, 0.0), "slide_left": 15.0, "left": true}, "two_high": {"barrel": Vector3(0.72, 0.60, 0.35), "sights": Vector3(-0.55, 0.75, 0.30), "wrist": Vector3(0.03, -0.22, 0.13), "pole": Vector3(-1.0, -0.6, -0.4), "pole_left": Vector3(0.6, -1.0, 0.0), "left": true}, "one_up": {"barrel": Vector3(-0.35, 0.93, -0.05), "sights": Vector3(0.0, -0.05, -0.97), "wrist": Vector3(-0.06, -0.11, 0.10), "pole": Vector3(-0.5, -1.0, -0.2)}, "one_down": {"barrel": Vector3(-0.05, -0.95, 0.30), "sights": Vector3(0.0, 0.30, 0.95), "wrist": Vector3(-0.05, -0.27, 0.02), "pole": Vector3(-0.4, 0.0, -1.0)}, ## the upright gun leaned back until the barrel lies on the shoulder, in the same grip: its sights down, so neither the gun nor the wrist rolls on the way "shoulder": {"only": true, "barrel": Vector3(0.0, 0.64, -0.77), "sights": Vector3(0.0, -0.77, -0.64), "wrist": Vector3(0.0, -0.005, 0.14), "pole": Vector3(-0.35, -1.0, -0.1)},   ## `only`: for a weapon that asks for it (long enough to lie there, no magazine in the way) ## the ALERT one (Director, 2026-12-19): the agent's own hip shot, the gun where the weapon's draw has it at its `hip` marker, against the chest "hip": {"draw": "hip", "left": true}, }`
- `CARRIES` = `[ ["male", "shotgun", {"one_up": {"sights": Vector3(0.45, 0.13, -0.88), "wrist": Vector3(-0.06, -0.11, 0.11), "pole": Vector3(-0.35, -1.0, -0.1)}, "shoulder": {}}], ["male", "assault_rifle", {}], ["male", "shotgun_sawed_off", {}], ["female", "shotgun_sawed_off", {"one_down": {"wrist": Vector3(-0.095, -0.26, 0.045)}}], ["male", "pistol", {"one_down": {"barrel": Vector3(0.10, -0.94, 0.30), "sights": Vector3(0.0, 0.30, 0.95)}}], ["female", "pistol", {}], ["male", "submachine_gun", {"two_low": {"barrel": Vector3(0.75, -0.62, 0.20), "sights": Vector3(0.50, 0.75, 0.40), "wrist": Vector3(0.04, -0.21, 0.11), "pole": Vector3(-1.0, -0.5, -0.4), "pole_left": Vector3(-0.2, -1.0, 0.0), "slide_left": 15.0}}], ]`
- `PISTOL_HOLDS` = `{ "one_down": {"barrel": Vector3(-0.04, -0.97, 0.22), "sights": Vector3(0.0, 0.22, 0.97), "wrist": Vector3(-0.07, -0.272, 0.03), "pole": Vector3(-0.3, 0.0, -1.0)}, "one_up": {"barrel": Vector3(-0.12, 0.99, 0.05), "sights": Vector3(0.0, 0.05, -0.99), "wrist": Vector3(-0.06, -0.02, 0.075), "pole": Vector3(0.1, -1.0, 0.05)}, "low": {"barrel": Vector3(0.03, -0.80, 0.60), "sights": Vector3(0.0, 0.60, 0.80), "wrist": Vector3(0.075, -0.205, 0.155), "pole": Vector3(-0.8, -0.5, -0.3), "pole_left": Vector3(0.8, -0.5, -0.3), "left": true}, }`
- `STOWS` = `{ "belt": {"on": "Hips", "at": Vector3(-0.104, 0.030, -0.024), "barrel": Vector3(0.03, -0.98, 0.12), "sights": Vector3(0.0, 0.12, 0.98), "pole": Vector3(0.0, 0.0, -1.0), "lift": {"at": Vector3(-0.112, 0.100, 0.035), "barrel": Vector3(0.05, -0.72, 0.69), "sights": Vector3(0.0, 0.69, 0.72)}}, "armpit": {"on": "Spine2", "at": Vector3(0.070, -0.040, 0.075), "barrel": Vector3(0.35, -0.45, -0.82), "sights": Vector3(0.20, 0.89, -0.40), "pole": Vector3(-0.75, -0.5, 0.45), "lift": {"at": Vector3(0.020, -0.030, 0.145), "barrel": Vector3(0.93, -0.30, 0.20), "sights": Vector3(0.28, 0.95, 0.0), "pole": Vector3(-0.8, -0.6, 0.1)}}, "front": {"on": "Hips", "at": Vector3(-0.080, 0.086, 0.055), "barrel": Vector3(0.18, -0.86, -0.46), "sights": Vector3(0.93, 0.0, 0.37), "pole": Vector3(-1.0, -0.05, -0.1), "lift": {"at": Vector3(-0.065, 0.125, 0.100), "barrel": Vector3(0.50, -0.50, 0.70), "sights": Vector3(0.30, 0.86, 0.40), "pole": Vector3(-0.8, -0.5, -0.3)}}, "back": {"on": "Hips", "at": Vector3(-0.032, 0.078, -0.085), "barrel": Vector3(0.22, -0.88, 0.39), "sights": Vector3(-0.87, 0.0, 0.49), "pole": Vector3(-0.80, -0.50, -0.45), "lift": {"at": Vector3(-0.112, 0.105, -0.040), "barrel": Vector3(0.0, -0.80, 0.60), "sights": Vector3(-0.30, 0.55, 0.78), "pole": Vector3(-0.3, -0.2, -0.9)}}, ## the Agent's, under the pack on his back (Director, 2026-12-25), its palm away from him, and its `lift` out at his right, behind him: said by the HAND (`at` its wrist, `fingers`, ## `thumb`), for every weapon he takes from there comes in it as its own hold has it (`PackDraw`). That far out the longest gun and a bat go round his hip without touching it "pack": {"on": "Spine2", "at": Vector3(-0.055, -0.128, -0.120), "fingers": Vector3(0.26, -0.95, -0.15), "thumb": Vector3(0.98, 0.0, 0.17), "pole": Vector3(-1.0, -0.3, -0.2), "lift": {"at": Vector3(-0.250, -0.090, -0.090), "fingers": Vector3(-0.65, -0.72, -0.25), "thumb": Vector3(0.3, -0.45, 0.8), "pole": Vector3(-0.7, -0.5, -0.7)}}, }`
- `FOREND_FROM_PALM` = `0.02`
- `IDLE_T` = `90.0 / 24.0`

---

### `circle_field_octagon_selftest.gd`

extends `SceneTree` · 53 lines

`godot/scripts/tools/circle_field_octagon_selftest.gd`

> R3D-SURFACES — the disc field's octagon: `CircleField3D.visible_radius` follows the feather (a hard edge keeps the whole disc, a soft one drops its invisible rim), and `QuadField3D._octagon_mesh` is a regular octagon whose inscribed circle is exactly that radius, so nothing visible is clipped and the rasterised area drops (the Moto pays per blended pixel).

**Constants / tuning**
- `CircleFieldClass` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `QuadFieldClass` = `preload("res://godot/scripts/geometry/quad_field3d.gd")`

---

### `cloth_flaps_selftest.gd`

extends `SceneTree` · 52 lines

`godot/scripts/tools/cloth_flaps_selftest.gd`

> Selftest — ClothFlaps3D (ROOF_MASTER_PLAN v0.30): a flap is thrown UP with the blast and falls to hang from the rim, in that order, and the mesh the node rebuilds each frame has the quads it should. The pose is a function of time only, so it is asserted without a board.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `coat_push_selftest.gd`

extends `SceneTree` · 154 lines

`godot/scripts/tools/coat_push_selftest.gd`

> coat_push_selftest — ACTOR D94, the legs push the coat. The drawing is checked by capture; this pins what a capture cannot see: that every shipped Agent carries the data the vertex shader reads (the `coat_push` numbers on the coat, COLOR and UV2 on the coat's vertices, nothing on the other pieces: a piece with no colour reads (1,1,1,1) and is never pushed), that `CoatPush3D` refuses a model without it, and that it feeds the shader what the skeleton says (a capsule's joints follow their bones, the pelvis turn is the identity at rest).

**Constants / tuning**
- `CoatPushRef` = `preload("res://godot/scripts/geometry/coat_push3d.gd")`
- `AGENTS` = `["MALE", "FEMALE", "MALE_LIGHT", "FEMALE_LIGHT"]`
- `SHADER_PATH` = `"res://godot/shaders/actor_mesh3d.gdshader"`
- `SPEC_KEYS` = `["r_thigh", "r_shin", "r_foot", "delta", "w_min", "w_max", "k_w"]`

---

### `control_scene_selftest.gd`

extends `SceneTree` · 137 lines

`godot/scripts/tools/control_scene_selftest.gd`

> ControlScene selftest, on the game sets themselves: both Agents work every lever, valve and terminal, there and back, from as near as the game has them and from further (MOVEMENT §11.3's I2, I3 and I4). It begins and ends on how he stands, each hand is on its grip all the while it holds it, his feet do not slide nor go into what it stands on, nothing jumps, and the model's moving part has its grip where the scene thinks it is.

**Constants / tuning**
- `Scene` = `preload("res://godot/scripts/geometry/control_scene.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `M` = `1.96`
- `PLACES` = `{ "lever_floor": [[0.56, 0.0, INF], [0.816, 0.0, INF]], "lever_wall": [[0.306, 0.663, 0.306], [0.408, 0.663, 0.408]], "lever_panel": [[0.403, 0.408, 0.306], [0.811, 0.408, 0.714], [0.811, 0.48, 0.714]], "terminal": [[0.403, 0.408, 0.306], [0.811, 0.408, 0.714], [0.811, 0.48, 0.714]], "valve_wall": [[0.306, 0.663, 0.306], [0.408, 0.663, 0.408]], "valve_pipe": [[0.56, 0.0, INF], [0.816, 0.0, INF]], }`
- `MET` = `0.002`
- `HELD` = `0.006`
- `SLIDE` = `0.003`
- `JUMP` = `0.03`
- `JOINTS` = `["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]`

---

### `cosmetic_density_selftest.gd`

extends `SceneTree` · 31 lines

`godot/scripts/tools/cosmetic_density_selftest.gd`

> Roadmap A1 (2026-10-07) — CosmeticDensity: the default is the identity (so every gate stays bit-identical), the tiers thin a count without erasing it, a bad value is refused loudly (falls back), and the factor is clamped to its floor.

---

### `cover_hands_selftest.gd`

extends `SceneTree` · 339 lines

`godot/scripts/tools/cover_hands_selftest.gd`

> His hands behind a cover while he aims at nothing (MOVEMENT §11.10, the Director's sheets "unnarmed" and "stealth"), on both figures, his hands free and a pistol low in both: each is where the sheet has it, no arm goes into the wall on any passage, nothing jumps, his left hand stays on the gun, and to look only his head is out.

**Constants / tuning**
- `Stance` = `preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")`
- `Hands` = `preload("res://godot/scripts/geometry/cover_hands.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `WEST` = `Vector2i(-1, 0)`
- `JOINTS` = `["Head", "Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "LeftToeBase", "RightToeBase", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand", "LeftHandMiddle1", "RightHandMiddle1"]`
- `QUICK` = `["Head", "LeftHand", "RightHand", "LeftToeBase", "RightToeBase"]`
- `SAMPLES` = `24`
- `JUMP` = `0.075`
- `ARM_CLEAR` = `0.03`
- `GRIP` = `0.02`

---

### `cover_long_selftest.gd`

extends `SceneTree` · 320 lines

`godot/scripts/tools/cover_long_selftest.gd`

> The LONG guns behind a cover (MOVEMENT §11.10, step 5), both figures, one gun of each hold (a shotgun, the longest rifle, a launcher in his right hand, the lightning gun): waiting, it is upright before him and behind the wall; out at the end or risen over a table it points ahead and is clear of it; on the way, and as it is drawn there, neither an arm nor an end of it goes into the wall; and on his knee it is at his eye before he leans out.

**Constants / tuning**
- `Stance` = `preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `WEST` = `Vector2i(-1, 0)`
- `GUNS` = `["shotgun", "sniper_rifle", "grenade_launcher_phmpzcngoa", "lightning_gun_nl8qwerow2"]`
- `ARMS` = `["LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]`
- `SAMPLES` = `14`
- `BARREL_PARTS` = `6`
- `ARM_CLEAR` = `0.025`
- `GUN_CLEAR` = `0.01`
- `AHEAD_DEG` = `12.0`
- `WALL_PAST` = `0.125`
- `FROM_U` = `0.2`
- `WAITS` = `1200`
- `THROW_SAMPLES` = `100`
- `THROW_CLEAR` = `0.025`
- `THROW_JUMP` = `0.09`

---

### `cover_query_selftest.gd`

extends `SceneTree` · 97 lines

`godot/scripts/tools/cover_query_selftest.gd`

> CoverQuery selftest (MOVEMENT §11.10 B): what covers him on each side, by height and width; where it ends; and which of it he uses for a target, on a made-up lattice.

**Constants / tuning**
- `Cover` = `preload("res://godot/scripts/world/cover_query.gd")`
- `HERE` = `Vector2i(5, 5)`
- `NORTH` = `Vector2i(0, -1)`
- `EAST` = `Vector2i(1, 0)`
- `SOUTH` = `Vector2i(0, 1)`
- `WEST` = `Vector2i(-1, 0)`

---

### `cover_run_selftest.gd`

extends `SceneTree` · 335 lines

`godot/scripts/tools/cover_run_selftest.gd`

> From cover to cover in one go (MOVEMENT §11.10, step 5), both figures, eight runs at once under the real `AgentCoverController`: he is off before he is all the way off the first cover and at the second one while he still comes to a halt there; between his knee and the gait he never stands up; his planted feet stay where they are, his legs do not cross, nothing jumps, and nothing of him or of the gun at his hip goes into either cover. Three more WALK it, in black or in his uniform, a guard after him: bent from cover to cover, his hands empty or the pistol low in both; upright with a long gun, and where his way ends at no cover. Measured frame by frame, so it runs itself again at a fixed 60 frames a second: a busy machine changes nothing in it.

**Constants / tuning**
- `Stance` = `preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")`
- `Controller` = `preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")`
- `Cover` = `preload("res://godot/scripts/world/cover_query.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `EAST` = `Vector2i(1, 0)`
- `JOINTS` = `["Hips", "Head", "LeftToeBase", "RightToeBase", "LeftFoot", "RightFoot", "LeftLeg", "RightLeg", "LeftUpLeg", "RightUpLeg", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]`
- `FACE` = `0.375`
- `TOP` = `0.5`
- `FPS` = `60`
- `PLANTED_Y` = `0.012`
- `SLIDES` = `0.10`
- `JUMP` = `0.045`
- `INSIDE` = `0.01`
- `FROM` = `Vector2i(5, 5)`
- `PACED` = `"paced"`
- `WAITS` = `600`

---

### `cover_stance_selftest.gd`

extends `SceneTree` · 852 lines

`godot/scripts/tools/cover_stance_selftest.gd`

> The Agent behind a cover (MOVEMENT §11.10), on both figures: the passages of `ActorCoverStance3D` end where the next begins and undo themselves with no jump; pressed he is behind the wall's end and out his gun is past it with his feet still behind it; and `AgentCoverController` puts him there only when it should, with nothing a guard he cannot see would give away.

**Constants / tuning**
- `Stance` = `preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")`
- `Controller` = `preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")`
- `Cover` = `preload("res://godot/scripts/world/cover_query.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `EAST` = `Vector2i(1, 0)`
- `WEST` = `Vector2i(-1, 0)`
- `JOINTS` = `["Head", "Hips", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftHand", "RightHand"]`
- `KNEES` = `["LeftLeg", "RightLeg"]`
- `HIPS` = `["LeftUpLeg", "RightUpLeg"]`
- `ARMS` = `["LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHandMiddle1", "RightHandMiddle1"]`
- `ARM_CLEAR` = `0.03`
- `HAND_CLEAR` = `0.08`
- `FIST_CLEAR` = `0.04`
- `EDGE_CLEAR` = `0.025`
- `PALM_CLEAR` = `0.01`
- `JUMP` = `0.05`
- `SAMPLES` = `40`
- `LEG_SAMPLES` = `20`

---

### `creep_gait.gd`

extends `SceneTree` · 318 lines

`godot/scripts/tools/creep_gait.gd`

> creep_gait — the Agent's CROUCHED WALK, made in code from his stealth walk and his kneel (MOVEMENT §11.10 C, 2026-12-31). For each figure: `sequences/<figure>/creep.json`          the walk, one stride that loops `sequences/<figure>/crouch_creep.json`   off his knee into it `sequences/<figure>/creep_stop.json`     out of it back onto his knee He never stands: his head stays no higher than on his knee. THE WALK is `sneak_gait.gd`'s: the same feet on the same floor (they do not slide there), a little wider, under a body carried much lower (`SEAT`), bent further (`BEND`), the legs solved to them and the knees out to the sides so that the chest goes down between them. A heel comes up where the shin would fold past what an ankle does (`ANKLE_MOST`). THE TWO PASSAGES cover their ground at the walk's own speed on the side of the walk and none on the side of the knee. In each one foot stands where it is; the other goes over from (or to) the walk's own path. The left foot of the stop lands where a move of one cell closes exactly, and the right one, its weight gone, steps up to where the kneel has it. Godot --headless --path . --script godot/scripts/tools/creep_gait.gd [-- --figure male] [--dry] after `sneak_gait.gd` and `tripo_game_clips.gd` (it reads the game set); then `tripo_game_clips.gd` again. A file with `"hand": true` is the Director's and is never written over.

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FPS` = `24.0`
- `FRAMES` = `28`
- `OUT_AT` = `9`
- `STOP_AT` = `14`
- `RISE_FRAMES` = `19`
- `STOP_FRAMES` = `19`
- `LANDS` = `9`
- `SETTLED` = `15`
- `SEAT` = `0.305`
- `BACK_BY` = `0.015`
- `BEND` = `Vector3(14.0, 11.0, 9.0)`
- `NECK_SHARE` = `0.35`
- `WIDER` = `{"Left": 0.013, "Right": -0.022}`
- `KNEE_OUT` = `0.55`
- `ANKLE_MOST` = `32.0`
- `SIDES` = `["Right", "Left"]`
- `HAND` = `Vector3(0.095, 0.060, 0.235)`
- `SWING` = `0.035`
- `ELBOW` = `Vector3(0.75, -1.0, -0.25)`

---

### `creep_selftest.gd`

extends `SceneTree` · 229 lines

`godot/scripts/tools/creep_selftest.gd`

> The crouched walk (MOVEMENT §11.10 C, `creep_gait.gd`) on the real figure under the real `Agent.move_along_path`, both Agents, every run at once: from his knee, one cell, three and round a corner; with a pistol up, which goes away first; and from and to his knee behind a tall wall and behind a table, off it both ways, round where he is first. He goes by that gait alone, his head never higher than on his knee, his planted feet stay where they are, no joint jumps, and he ends as he knelt. Measured frame by frame, so it runs itself again at a fixed 60 frames a second.

**Constants / tuning**
- `Controller` = `preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")`
- `Cover` = `preload("res://godot/scripts/world/cover_query.gd")`
- `Runs` = `preload("res://godot/scripts/tools/cover_run_selftest.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `NORTH` = `Vector2i(0, -1)`
- `JOINTS` = `["Hips", "HeadTop_End", "LeftToe_End", "RightToe_End", "LeftLeg", "RightLeg", "LeftHand", "RightHand"]`
- `FROM` = `Vector2i(5, 5)`
- `PACED` = `"paced"`
- `WAITS` = `600`
- `OVER` = `0.02`
- `PLANTED_Y` = `0.006`
- `SLIDES` = `0.04`
- `JUMP` = `0.06`
- `ENDS` = `0.01`

---

### `detonation_plan_selftest.gd`

extends `SceneTree` · 998 lines

`godot/scripts/tools/detonation_plan_selftest.gd`

> E-PLAN — DetonationPlanBuilder selftest (EXPLOSION_REBUILD_MASTER_PLAN Task 4, 2026-08-07). Rodar: godot --headless --script res://godot/scripts/tools/detonation_plan_selftest.gd Boots the REAL PLAYGROUND map through the exact room.gd::load_map() path (mirrors the deleted damage_atom_bake_selftest.gd's own MinimalRoom scaffold), runs DetonationPlanBuilder.build_plan() against a REAL grenade throw at a real wall's own GU, and proves: 1. The Task 4 gate itself — a printed wave census (cell counts per ring, per wave kind) from a real detonation, not a synthetic fixture. 2. Every dented/cracked/expose entry carries a real, resolved (source_id, atlas_coords, alt) triple — never a placeholder. 3. build_plan() never mutates the live TileMapLayer — every placed cell's (source_id, atlas_coords, alt) is BYTE-IDENTICAL before and after, proven by a real snapshot diff, not by re-reading the code's own claim. 4. The exposure fallback (§2/B5) fires for real: at least one destroy entry carries a non-empty `expose` array once the crater opens the floor. 5. smoke_ring_weights is consumed for real (duration/scale fall off with ring, matching the JSON's own weights) — the "still unread" gap Task 3's closure note flagged. 6. The per-tier ring gates from the REAL frag_grenade.json hold on real data: crack_ring_weights[0]=0.0 means ring 0 never has a cracked entry, dent_ring_weights[2]=0.0 means ring 2 never has a dented one. 7. E-EMBER-01: a real blast at PLAYGROUND's own WOOD wall queues embers, every one on a SURVIVING combustible voxel 6-adjacent to a hole this same blast opens — cell->material read off the live registries, not assumed. Non-zero on real data is the point: this is the exact shape of failure the floor-dent case (69 on a fixture, 0 on PLAYGROUND) is remembered for. 8. E-SMOKE-TINT-01: every per-voxel smoke entry carries the material it came from, without which the choreographer cannot tint the puff. 9. E-EMBER-02: fire creeps UPWARD one level at a time (every rung sits directly above another lit voxel and burns shorter than it), the creep is FNV-1a-deterministic across two builds of the same blast, and an ember COOLS yellow-hot -> deep red while dimming — the one detail the Director first described inverted and then corrected. 10. E-DEBRIS-01: dust/sparks/chips fire only on cells the blast DESTROYS, only on materials their own rule lists, with counts inside their range and identical across two builds — plus the contract that a ctx carrying no debris policy produces exactly zero, so no pre-existing caller moved. Every expectation is checked against the REAL plan/registry/renderer state — never read back from the code under test's own success claim.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`
- `BombRegistryClass` = `preload("res://godot/scripts/systems/destruction/bomb_registry.gd")`
- `WallEdgeDataClass` = `preload("res://godot/scripts/world/wall_edge_data.gd")`
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`
- `TileSemanticsClass` = `preload("res://godot/scripts/world/tile_semantics.gd")`
- `EmberOverlayClass` = `preload("res://godot/scripts/overlays/ember_overlay.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_1_wave_census(plan: Dictionary, source_gu: Vector2i) -> void:`
- `func test_3_no_live_layer_mutation(before: Dictionary, after: Dictionary) -> void:`
- `func test_4_exposure_fallback(plan: Dictionary) -> void:`
- `func test_5_smoke_ring_weights_consumed(plan: Dictionary, bomb_def) -> void:`
- `func test_6_real_ring_gates(plan: Dictionary, bomb_def) -> void:`
- `func test_7_ember_wave_on_real_wood(built: Dictionary, bomb_def, ctx: Dictionary) -> void:`
- `func test_8_smoke_entries_carry_material(plan: Dictionary) -> void:`
- `func test_9_ember_climb_and_cooling_ramp(built: Dictionary, bomb_def, ctx: Dictionary) -> void:`
- `func test_10_debris_wave(built: Dictionary, bomb_def, ctx: Dictionary) -> void:`
- `func test_11_burnt_embers_on_real_fabric(built: Dictionary, bomb_def, ctx: Dictionary) -> void:`

---

### `dev_flags_selftest.gd`

extends `Node` · 134 lines

`godot/scripts/tools/dev_flags_selftest.gd`

> DIAG-01 Test: the DevFlags seam. ⚠️ RUNS AS A SCENE, not as a `--script` SceneTree — `DevFlags` is an autoload, and Godot registers autoload names as parse-time globals only when a MAIN SCENE runs. Under `--script` this file would fail to LOAD, not merely fail its assertions. `run_selftests.py` knows to launch a `*_selftest.tscn` that way. (`version_info_selftest` carries the same warning for the same reason.) ⚠️ `SceneTree.quit(code)` is DEFERRED, so every failing branch must `return` as well — otherwise a later `quit(0)` OVERWRITES the failure's exit code and the suite reports PASS. WHAT THIS PINS, and why each one is here rather than assumed: 1. The autoload exists and answers. 2. **The environment wins over the file.** This is the property that makes the seam safe to introduce at all: desktop behaviour has to stay bit-identical, so a stale flags file must never override what a developer typed on the command line. 3. An unset flag returns the caller's fallback, and `on()` is false — the project's `== "1"` convention, not "any non-empty value". 4. `num()` refuses a non-integer instead of silently yielding 0. A flag typo that reads as zero is the kind of defect that passes for the whole life of the bug.

**Constants / tuning**
- `FLAG_ENV` = `"INFILTRAITOR_SELFTEST_DEVFLAG"`
- `FLAG_NAME` = `"SELFTEST_DEVFLAG"`

---

### `device_scene_selftest.gd`

extends `SceneTree` · 158 lines

`godot/scripts/tools/device_scene_selftest.gd`

> DeviceScene selftest, on the game sets themselves: both Agents use each device, on their feet, on one knee and at a low cover, out of the pocket and out of the pack (MOVEMENT §11.3's H6 and H7). It begins and ends on how he stands, his feet do not move, his hands get to where they are asked, nothing jumps, and the device stays in his right hand.

**Constants / tuning**
- `Device` = `preload("res://godot/scripts/geometry/device_scene.gd")`
- `DeviceUse` = `preload("res://godot/scripts/world/controllers/device_use.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `PackDraw` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `Gesture` = `preload("res://godot/scripts/geometry/actor_gesture3d.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `MET` = `0.003`
- `REACHED` = `0.012`
- `SLIDE` = `0.002`
- `JUMP` = `0.05`
- `ON_IT` = `0.004`
- `IN_IT` = `0.005`
- `ELBOW` = `0.03`
- `NEAR` = `0.13`
- `JOINTS` = `["Hips", "Head", "RightArm", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]`

---

### `dropped_weapons_selftest.gd`

extends `SceneTree` · 60 lines

`godot/scripts/tools/dropped_weapons_selftest.gd`

> DroppedWeapons3D selftest: a weapon that leaves a hand comes to rest flat on the floor where it was sent, let go or struck away, from any way it was held; and the floor remembers it by its cell until it is taken.

**Constants / tuning**
- `Dropped` = `preload("res://godot/scripts/geometry/dropped_weapons3d.gd")`
- `SIZE` = `Vector3(0.7, 0.12, 0.04)`

---

### `dump_glass_openings.gd`

extends `SceneTree` · 61 lines

`godot/scripts/tools/dump_glass_openings.gd`

> GLASS CRACK-04 — print the opening family as JSON, for the sheet generator. Rodar: /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \ --script godot/scripts/tools/dump_glass_openings.gd ⚠️ THE FAMILY HAS ONE AUTHORITY AND IT IS `glass_opening.gd`. The fracture sheets are generated in Python, and a Python copy of the twelve polygons would be a second definition of the shape the whole track exists to keep single — drifting silently the first time a member is retuned, with the art quietly describing a hole the engine no longer cuts. So the generator ASKS. This prints, and `gen_fracture_sheet.py` runs it and reads stdout; nothing is stored in the repo to go stale. Output: one JSON object, `{"openings": [{id, size, r_max, radii: [...]}, ...]}`, with `radii` sampled at `SAMPLES` evenly spaced angles from +run counter-clockwise — the boundary distance the generator starts each crack from.

**Constants / tuning**
- `GlassOpeningClass` = `preload("res://godot/scripts/systems/destruction/glass_opening.gd")`
- `SAMPLES` = `180`

---

### `earth_variant_selftest.gd`

extends `SceneTree` · 146 lines

`godot/scripts/tools/earth_variant_selftest.gd`

> DESTRUCTION_MASTER_PLAN D2/D4 — EarthVariantSelector selftest. Rodar: godot --headless --script res://godot/scripts/tools/earth_variant_selftest.gd This is the "core, isolated, verified before anything consumes it" prompt: no VoxelBoard/TileSet/Slab wiring here on purpose — that's the next wave.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_determinism() -> void:`
- `func test_range() -> void:`
- `func test_not_constant() -> void:`
- `func test_distribution_uses_all_variants() -> void:`
- `func test_fnv1a_static_call_matches_instance_call() -> void:`

---

### `fixed_floor_selftest.gd`

extends `SceneTree` · 151 lines

`godot/scripts/tools/fixed_floor_selftest.gd`

> DESTRUCTION_MASTER_PLAN D13 — fixed floor level selftest. Rodar: godot --headless --script res://godot/scripts/tools/fixed_floor_selftest.gd Proves register_fixed_level() (the 7 non-destructible levels) and register_slab() (the 1 destructible top) compose into the full D13 8-level stack — without the fixed levels ever touching Slab/Voxel/dirty-tracking. R3D-END (END-1): [1] (the 64 placed cells' variant) went with the 2D board (it read placed TILES; no tile is written any more). The rest stays until END-4 deletes `register_fixed_level()` and the level layers.

**Constants / tuning**
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_fixed_level_does_not_touch_slab_registry() -> void:`
- `func test_one_call_builds_only_the_requested_level() -> void:`
- `func test_full_d13_stack_top_destructible_rest_fixed() -> void:`

---

### `floor_integration_selftest.gd`

extends `SceneTree` · 247 lines

`godot/scripts/tools/floor_integration_selftest.gd`

> DESTRUCTION_MASTER_PLAN Part 2 — real map integration selftest. Rodar: godot --headless --script res://godot/scripts/tools/floor_integration_selftest.gd Drives the REAL RoomBuilder.build_from_layout() against a REAL compiled map (PLAYGROUND, via FileMapSource + MapCompiler — the exact same path room.gd::load_map() uses), not a synthetic map_spec. Proves the floor integration lands correctly end-to-end: every GU gets a real Slab at level -1, cells round-trip against an independently re-derived hash, and the existing wall/prop pipeline is unaffected.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_real_playground_map_gets_a_real_floor() -> void:`

---

### `floor_openings_selftest.gd`

extends `SceneTree` · 88 lines

`godot/scripts/tools/floor_openings_selftest.gd`

> R3D-SURFACES SM-6b — `FloorOpenings` and its path into the floor: which cells an opening carves (slats with a frame, a bare shaft, a multi-GU rectangle), that `SlabGenerator` really builds slabs WITHOUT them on both floor levels, and that the section reaches the compiler on the real gallery map.

**Constants / tuning**
- `FloorOpeningsClass` = `preload("res://godot/scripts/geometry/floor_openings.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`

---

### `floor_pile_tiles_selftest.gd`

extends `SceneTree` · 78 lines

`godot/scripts/tools/floor_pile_tiles_selftest.gd`

> R3D-SURFACES tile culling — `FloorPile3D.tile_mask` keeps exactly the tiles that hold alpha, and a pile built with `cull_tiles` rasterises only those: a stamp opaque in one corner becomes one small quad, an empty one nothing, a full one the same quad as before; the mipmap chain is built.

**Constants / tuning**
- `FloorPileClass` = `preload("res://godot/scripts/geometry/floor_pile3d.gd")`

---

### `floor_zone_bake_selftest.gd`

extends `SceneTree` · 191 lines

`godot/scripts/tools/floor_zone_bake_selftest.gd`

> FLOOR-BAKE-01 — floor-zone photographic ground bake selftest. Rodar: godot --headless --script res://godot/scripts/tools/floor_zone_bake_selftest.gd R3D-END END-4: the compositor and the baked lookup are gone, and with them criteria [1]-[3] (the shared page family, the resolved atoms, pixel continuity, isotropy and the full-colour modulate) and [4] (END-1). What survives is the data contract: 5. ROTATION: building the E view puts a zone's Slab material at the correctly-rotated GU, exactly like roof's block rotation 6. BUFFER RING (R3D-FINISH F2): the ring around the playable area is the SAME ground as the playable edge it continues The expectation is re-derived locally (own rotation math), never read back from the code under test.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `FLOOR_TOP_LEVEL` = `GeometryCoords.FLOOR_TOP_LEVEL`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_5_zones_follow_declared_material() -> void:`
- `func test_6_buffer_ring_continues_the_edge_ground() -> void:`

---

### `fluid_container_selftest.gd`

extends `SceneTree` · 165 lines

`godot/scripts/tools/fluid_container_selftest.gd`

> FluidContainer (2026-10-19) — a body of liquid takes the shape of what holds it, read from voxel columns: a pit fills wall to wall, a divider splits it, a raised pipe's bore pours down into the pit below (a fall), a grating's bars hold back a thick liquid, an unclosed container is cut and said, and a breached divider lets the liquid in after `refresh`. The worlds are synthetic (a set of solid voxels) laid out the way the game's are: the floor slabs at levels 78-79, a pit's bed at 79 - dig, the floor top at 80.

**Constants / tuning**
- `ContainerClass` = `preload("res://godot/scripts/systems/fluid_container.gd")`
- `PlaneClass` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `FLOOR` = `80`

---

### `fluid_plane_selftest.gd`

extends `SceneTree` · 169 lines

`godot/scripts/tools/fluid_plane_selftest.gd`

> M6 F1 — `FluidPlane`: mass is conserved, the same inputs give the same depths, a channel fills from its source toward its drain, a body whose level reaches the rim overflows (the level rises to the curb), and a GRATE lets a thin liquid through and stops a thick one.

**Constants / tuning**
- `FluidPlaneClass` = `preload("res://godot/scripts/systems/fluid_plane.gd")`

---

### `geometry_selftest.gd`

extends `SceneTree` · 232 lines

`godot/scripts/tools/geometry_selftest.gd`

> Geometry Module — Selftest: minimal validation Headless selftest Usage: godot --headless --script geometry_selftest.gd

---

### `glass_crack_selftest.gd`

extends `SceneTree` · 1690 lines

`godot/scripts/tools/glass_crack_selftest.gd`

> GLASS_MASTER_PLAN §8.1 / CRACK-01 — the CRACKED tier for glass. Rodar: python3 tools/persistent/run_selftests.py --only glass_crack §8.1 was written up as a CONTRADICTION: the art order's step 3 asked to raise `glass.json`'s `crack_factor` above 0 and add `glass` to `IMPACT_DECAL_MATERIALS`, which together make `voxel_decal_selftest` [12] demand `decal_crack_glass_{0,1,2}.png` — the per-voxel crack family G-D21 explicitly folded into the fracture SHEET. The resolution (Director, 2026-09-02): glass reaches CRACKED by the route it ALREADY has — `ShotPunchTable.damage_state_for()` returns CRACKED for a sub-breach glass hit — and NOT through the blast `crack_factor` probability path. So `crack_factor` stays 0.0, `glass` stays out of both decal lists, and the whole [12] coupling is untouched. Glass is simply the first material whose CRACKED art is a sheet, not a decal family. This suite is the guard on that resolution — it fails if a future edit "fixes" §8.1 by commissioning the decal family, and (from CRACK-01 stages B/C) it grows to pin the render and the shot-path event. What each test catches: [1] the CRACKED tier going unreachable for glass — the enum path breaking. [2] a crack DECAL FAMILY appearing for glass — in data, in the wiring lists, or on disk. [3] the fracture SHEETS (the real CRACKED art) going missing or unimported. [8] the crack coming back INSIDE the pane shader (glass_pane3d) — CRACK-02 / G-D27 took it out of the voxel because a crack drawn there inherits `dim`, `cover` and the quad seams, and no tuning survives that; and a uniform the mirror feeds that glass_crack3d.gdshader does not declare (dropped with no error). [11] a crack bleeding past the frame of the pane it is on. [12] G-D30's cut reading anything other than the live glass state (the store's pane cells), the occupancy rows going upside down, or the dial collapsing to a boolean. [13] S-3's rebuild path acquiring side effects — a perspective flip that re-damages the pane it is only supposed to redraw. [16] the opening FAMILY going malformed — an opening that does not leave the struck cell, a pooled id with no shape, a pick that stops hashing, or the SHEET's void drifting from the voxel cut (G-D34's whole point). [15] the applied hole drifting from the opening it claims to be — a cell cut that coverage() calls outside, or left whole that it calls PARTIAL — and the rebuild path (a flip, a load) shaping different cells from the shot path. [22] a rotation re-shaping every standing hole with the DEFAULT opening — CRACK-04, GLASS §16.13. The mechanism was never broken; the ORDER was. The perspective rebuild renders the pane intact, erases the recorded holes back out of it and flushes, so unless it CLAIMS first the flush sees a batch of unclaimed erases and invents a shape for each. R3D-END (END-2): [10] (the 2D sprite's transform on the wall-face basis), [14] (the shard ATOMS a cell's cut was drawn with) and [20] (the remnant atom) went with the 2D board, whose tiles they drew; the openings, the shaped cells, the occupancy and the sheet are what the 3D board draws from, and those stay pinned.

**Constants / tuning**
- `ShotPunchTableClass` = `preload("res://godot/scripts/systems/destruction/shot_punch_table.gd")`
- `MaterialResistanceTableClass` = `preload("res://godot/scripts/systems/destruction/material_resistance_table.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `GlassMaterialsClass` = `preload("res://godot/scripts/systems/glass_materials.gd")`
- `GlassCrackClass` = `preload("res://godot/scripts/systems/destruction/glass_crack.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `GlassOpeningClass` = `preload("res://godot/scripts/systems/destruction/glass_opening.gd")`
- `GlassShatterClass` = `preload("res://godot/scripts/systems/destruction/glass_shatter.gd")`
- `CRACK_DECAL_TEMPLATE` = `"res://ASSETS/materials/glass/decals/decal_crack_glass_%d.png"`
- `FRACTURE_TEMPLATE` = `"res://ASSETS/materials/glass/fracture_glass_%s.png"`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_glass_reaches_cracked_through_the_shot_ladder() -> void:`
- `func test_glass_has_no_crack_decal_family() -> void:`
- `func test_the_fracture_sheets_are_the_cracked_art() -> void:`
- `func test_plan_pane_crack_marks_standing_glass_in_radius() -> void:`
- `func test_plan_pane_crack_skips_destroyed_and_banded_frame() -> void:`
- `func test_plan_pane_crack_run_axis_follows_the_face() -> void:`
- `func test_wide_for_blowout_splits_the_arsenal() -> void:`
- `func test_the_glass_shaders_split_the_crack_out() -> void:`
- `func test_apply_spawns_a_sprite_and_gd24_crosses() -> void:`
- `func test_the_pane_bounds_clip_the_sprite() -> void:`
- `func test_the_occupancy_cut_reads_the_live_tilemap() -> void:`
- `func test_sprite_spec_is_render_only() -> void:`
- `func test_the_opening_family_is_well_formed() -> void:`
- `func test_only_the_four_orthogonal_neighbours_become_shards() -> void:`
- `func test_the_armored_sheet_is_chosen_by_the_pane_not_the_weapon() -> void:`
- `func test_the_craze_field_covers_the_pane_and_tiles() -> void:`
- `func test_the_craze_field_is_cut_to_the_holes() -> void:`
- `func test_an_unclaimed_hole_is_reshaped_and_the_replay_claims_first() -> void:`

---

### `glass_fall_selftest.gd`

extends `SceneTree` · 454 lines

`godot/scripts/tools/glass_fall_selftest.gd`

> GLASS_MASTER_PLAN §5.4 / §18.5 — GlassFall selftest. Rodar: python3 tools/persistent/run_selftests.py --only glass_fall G-D16a's claim is that ONE rule — fall to the first horizontal surface below — produces every case the Director named without a branch per case. G4-4 adds a second: the shard first SCATTERS a few cells from its own column (G-D41), and a grenade's shockwave BIASES that scatter downrange (G-D42). So the tests are those cases, on the same function, with nothing changing but the geometry underneath and the `impulse` on top: [1] a pane over bare floor            -> the base pile, count preserved [2] the same pane over a counter      -> the counter top, not the floor [3] a skylight two storeys up         -> the floor below, a whole storey down [4] glass under glass                 -> falls THROUGH, does not rest on it [5] nothing underneath                -> NO_LANDING, dropped, not faked [6] scatter conserves and concentrates -> 24 shards, a band near the column [7] the scatter shape                 -> mostly 0, a tail to 3, never past it [8] the shockwave biases downrange    -> the mean shifts, some clear the tail [9] lift widens the scatter           -> SYNTHETIC, no real map exercises it [10] determinism                       -> two identical plans, byte for byte

**Constants / tuning**
- `GlassFallClass` = `preload("res://godot/scripts/systems/destruction/glass_fall.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_pane_over_bare_floor_piles_at_the_base() -> void:`
- `func test_a_counter_catches_the_shards_before_the_floor() -> void:`
- `func test_a_skylight_drops_a_whole_storey() -> void:`
- `func test_glass_is_not_a_surface() -> void:`
- `func test_nothing_underneath_is_no_landing() -> void:`
- `func test_scatter_conserves_and_concentrates() -> void:`
- `func test_the_scatter_shape() -> void:`
- `func test_the_shockwave_biases_downrange() -> void:`
- `func test_lift_widens_the_scatter() -> void:`
- `func test_determinism() -> void:`
- `func test_the_shockwave_is_radial_not_parallel() -> void:`
- `func test_the_sliced_index_is_the_one_shot_index() -> void:`

---

### `glass_shard_shapes_capture.gd`

extends `SceneTree` · 147 lines

`godot/scripts/tools/glass_shard_shapes_capture.gd`

> GLASS G4-1 — photograph the shard shape family, from the SHIPPED data. Rodar: /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \ --script godot/scripts/tools/glass_shard_shapes_capture.gd ⚠️ IT RASTERISES `GlassShardShapes` ITSELF, never a copy of the numbers. A preview drawn from a transcription would be a picture of a second family that happens to look similar, and the whole point of a true-size check is that it is the thing that ships. Three bands, because they answer different questions: 1. the five free members, magnified — what each shape IS 2. every member x every anchor placement (G-D39) — how it hangs 3. TRUE SIZE — the only band that decides anything. A voxel's face is 20 px tall (`GeometryCoords.VOXEL_STEP_PX`), so a shard at G-D44's band is 10 to 20 px, and detail that reads beautifully in band 1 dissolves here.

**Constants / tuning**
- `ShardShapes` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `OUT_PATH` = `"res://Screenshots/history/glass_shard_family_2026-09-05.png"`
- `BG` = `Color(0.086, 0.094, 0.110)`
- `CELL` = `Color(0.172, 0.184, 0.207)`
- `CELL_EDGE` = `Color(0.255, 0.274, 0.309)`
- `GLASS` = `Color(0.769, 0.910, 0.957)`
- `BRICK` = `Color(0.659, 0.361, 0.290)`
- `LABEL` = `Color(0.55, 0.58, 0.63)`
- `STUDY_PX` = `120`
- `TRUE_PX` = `20`

---

### `glass_shard_shapes_selftest.gd`

extends `SceneTree` · 508 lines

`godot/scripts/tools/glass_shard_shapes_selftest.gd`

> GLASS G4-1 / G-D38 + G-D39 + G-D44 — GlassShardShapes selftest. Rodar: python3 tools/persistent/run_selftests.py --only glass_shard_shapes [1] G-D44's size law, member by member, with the measured numbers printed [2] every member is ANGULAR — straight chords, not a round blob [3] the size law has TEETH: a filled cell is rejected by it [4] the anchored form stays in its cell, touches its edge, and is FLAT there [5] a corner anchor is cut on BOTH edges, not on a 45 degree plane [6] the flop is a different placement, not the same polygon twice [7] every member is REACHABLE by pick() [8] the family shares no member with GlassOpening [9] an empty anchor mask invents no placement

**Constants / tuning**
- `ShardShapes` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `OpeningClass` = `preload("res://godot/scripts/systems/destruction/glass_opening.gd")`
- `RainClass` = `preload("res://godot/scripts/overlays/glass_rain_overlay.gd")`
- `EPS` = `0.0005`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_size_law() -> void:`
- `func test_members_are_angular() -> void:`
- `func test_the_size_law_has_teeth() -> void:`
- `func test_anchored_form_is_flush_and_flat() -> void:`
- `func test_a_corner_is_cut_on_both_edges() -> void:`
- `func test_the_flop_is_a_different_placement() -> void:`
- `func test_every_member_is_reachable() -> void:`
- `func test_no_member_is_shared_with_glassopening() -> void:`
- `func test_an_empty_mask_invents_nothing() -> void:`
- `func test_the_atlas_holds_five_distinct_cells() -> void:`
- `func test_the_rain_ages_in_frames_and_frees_itself() -> void:`

---

### `glass_shatter_selftest.gd`

extends `SceneTree` · 1588 lines

`godot/scripts/tools/glass_shatter_selftest.gd`

> GLASS_MASTER_PLAN §5.1 / G-D11 — GlassShatter selftest. Rodar: python3 tools/persistent/run_selftests.py --only glass_shatter Pins `GlassShatter.p_shatter()` against the Director-approved target distribution BY READING THE SHIPPED WEAPON JSONS (res://weapons/*.json), the same discipline `test_no_shipped_weapon_reaches_the_cascade` uses for the cascade ceiling: a later balance edit to a weapon's `punch` fails this suite rather than silently turning a pistol into a pane-breaker. What each test catches: 1. The curve drifting off the target table for any shipped round. 2. The shotgun's 24-pellet compound odds drifting off ~38%. 3. The flat bottom eroding — a weak hit gaining a shatter chance. 4. The ceiling reaching 1.0 — a common round GUARANTEEING a full shatter (only a primed armored pane may, G-D15). 5. Monotonicity — more punch must never mean less shatter chance. 6. The roll being deterministic and honouring the probability.

**Constants / tuning**
- `GlassShatterClass` = `preload("res://godot/scripts/systems/destruction/glass_shatter.gd")`
- `ShotPunchTableClass` = `preload("res://godot/scripts/systems/destruction/shot_punch_table.gd")`
- `WeaponDefClass` = `preload("res://godot/scripts/systems/destruction/weapon_def.gd")`
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`
- `WorldDeltaClass` = `preload("res://godot/scripts/systems/prediction/world_delta.gd")`
- `BombDefClass` = `preload("res://godot/scripts/systems/destruction/bomb_def.gd")`
- `TARGETS` = `{ "smg": 0.00, "pistol": 0.025, "revolver": 0.16, "assault_rifle": 0.44, "sniper_rifle": 0.81, }`
- `SINGLE_TOL` = `0.06`
- `PELLET_TARGET` = `0.02`
- `BLAST_TARGET` = `0.38`
- `BLAST_TOL` = `0.08`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_curve_matches_the_arsenal_targets() -> void:`
- `func test_shotgun_blast_compound_odds() -> void:`
- `func test_flat_bottom_and_capped_ceiling() -> void:`
- `func test_monotonic_in_punch() -> void:`
- `func test_roll_is_deterministic_and_honours_probability() -> void:`
- `func test_region_radius_scales_with_punch() -> void:`
- `func test_small_pane_is_binary_with_remnants() -> void:`
- `func test_big_pane_partial_then_full() -> void:`
- `func test_remnant_floor_never_leaves_zero_border() -> void:`
- `func test_blast_glass_punch_reliable_inside_zero_outside() -> void:`
- `func test_banded_pane_never_destroys_its_own_frame_bands() -> void:`
- `func test_unanchored_pane_keeps_nothing() -> void:`
- `func test_layer_falloff_weakens_each_successive_pane() -> void:`
- `func test_local_hole_does_not_wall_off_the_flood() -> void:`
- `func test_armored_takes_the_whole_pane_and_leaves_fewer_remnants() -> void:`
- `func test_indestructible_never_breaks_and_stops_the_round() -> void:`
- `func test_glass_never_dents() -> void:`
- `func test_per_placement_class_overrides_the_material() -> void:`
- `func test_only_rifle_class_pierces_armored_glass() -> void:`
- `func test_cook_proposes_the_opening_and_only_commit_claims_it() -> void:`
- `func test_a_pane_the_blast_does_not_take_crazes() -> void:`
- `func test_the_survivors_leave_the_function() -> void:`
- `func test_a_remnant_is_orphaned_when_its_frame_is_destroyed() -> void:`
- `func test_shockwave_edge_is_jittered() -> void:`
- `func test_rim_shards_cling_to_the_torn_glass_edge() -> void:`

---

### `glass_transparency_selftest.gd`

extends `SceneTree` · 436 lines

`godot/scripts/tools/glass_transparency_selftest.gd`

> GLASS_MASTER_PLAN G1 — glass transparency routing selftest. Rodar: python3 tools/persistent/run_selftests.py --only glass_transparency Born as the round-trip proof of G1's routing of glass cells onto their own tile layers (G-D1); what it still pins is the glass STATE and grouping those layers used to carry, now asked of the store and the grouper. R3D-END (END-1): the tests that read which TILE LAYER a glass voxel landed on ([1] Option A's mirror, [1b] the seam cull, [2] lazy sublayers, [3] concrete on the opaque layer, [4] a destroyed pane cell erased from its layer) went with the 2D board: no tile is written any more, and the glass state lives in the `VoxelStore` (R3D-14). [7] now reads the store's pane cells; [12] reads the plan's tile-less entry. END-2 took [11] (per-member pane atoms and the tint in their BLUE channel: the 3D board tints each member's material directly). What is left, worst first: 5. Intact glass dropped from `build_occupancy()` — the light field would stop seeing the pane. 7. A G-D9 brick band read as pane glass (or the reverse) — a brick sill that cracks and rains shards. 6/10. Panes grouped wrong (`GlassPaneGrouper`) — a plain pane merged into an armoured one defeats the armour. 8. Glass occluding (O7) — the cutaway would ghost a see-through pane. 9. A pane larger than the fracture sheet accepted silently (G-D23). 12. A damaged glass voxel yielding an opaque plan entry (GLASS-OLIVE).

**Constants / tuning**
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_glass_pane_ids_group_the_surface() -> void:`
- `func test_material_bands_route_per_level() -> void:`
- `func test_glass_does_not_occlude() -> void:`
- `func test_intact_glass_still_blocks_light() -> void:`
- `func test_pane_size_ceiling_is_enforced() -> void:`
- `func test_two_glass_materials_are_two_panes() -> void:`
- `func test_a_damaged_glass_voxel_yields_no_opaque_tile_entry() -> void:`

---

### `grenade_roll_selftest.gd`

extends `SceneTree` · 71 lines

`godot/scripts/tools/grenade_roll_selftest.gd`

> The bowled grenade's way (`GrenadeRoll`): as meant it ends on the target; run over bumps it ends near it, never through a wall, the same for the same seed; and how far off it ends, told.

**Constants / tuning**
- `Roll` = `preload("res://godot/scripts/systems/grenade_roll.gd")`
- `HAND` = `0.2`
- `TRIES` = `400`

---

### `ground_canvas3d_selftest.gd`

extends `SceneTree` · 246 lines

`godot/scripts/tools/ground_canvas3d_selftest.gd`

> Ground-canvas selftest — RENDER3D R3D-5b. Run: python3 tools/persistent/run_selftests.py --only ground_canvas3d_selftest The claim: an overlay drawn through `GroundCanvas3D` lands on the SAME PIXELS it would have drawn in 2D — every vertex of every polygon, line quad and circle, carried onto the ground plane and projected through a real `Camera3D`, comes out at the 2D point it came from. If that holds, moving the overlay onto the ground changes its depth and nothing else. The camera and the 2D→ground affine are built exactly as `Board3DLive._make_camera()` builds them; a comparison against the canvas's own maths would pass whatever the constants said.

**Constants / tuning**
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`
- `PPU` = `256.0 / sqrt(2.0)`
- `EPS_PX` = `0.05`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_polygon_vertices_land_on_their_pixels() -> void:`
- `func test_line_is_a_quad_of_the_asked_width() -> void:`
- `func test_circle_and_polyline() -> void:`
- `func test_owner_transform_is_applied() -> void:`
- `func test_empty_draw_publishes_nothing() -> void:`
- `func test_per_vertex_colours_and_positions() -> void:`
- `func test_rect_transform_and_string() -> void:`

---

### `ground_decals_selftest.gd`

extends `SceneTree` · 80 lines

`godot/scripts/tools/ground_decals_selftest.gd`

> R3D-SURFACES S2 — the `ground_decals` section, end to end on the real FLOOR_ZONES_TEST map: FileMapSource reads it, MapCompiler forwards `ground_decal_instances` shifted by the buffer, the voxel lattice (1/8 GU) holds, a variant is a stable pick, and a decal ends with the floor-top voxel under its footprint (and only then).

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `GroundDecals3DClass` = `preload("res://godot/scripts/geometry/ground_decals3d.gd")`

---

### `ground_grid_selftest.gd`

extends `SceneTree` · 117 lines

`godot/scripts/tools/ground_grid_selftest.gd`

> GroundGrid selftest — RENDER3D R3D-5a. Run: python3 tools/persistent/run_selftests.py --only ground_grid_selftest The claim: `GroundGrid` IS the lattice the floor TileMapLayer gives, so replacing the layer's `map_to_local()` with it in input and in every actor's placement changes nothing. Asserted against a real TileMapLayer on a TileSet with the game's own lattice settings — not against the formula's own output — for a range of cells (negative ones included) and for random points, including the exact algorithm `Room` uses to pick a tile under a click (`_screen_to_tile`).

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `OFFSET` = `Vector2(-37.0, 21.0)`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_map_to_local_matches_the_tilemap() -> void:`
- `func test_cell_containing_matches_the_room_pick() -> void:`
- `func test_cell_center_round_trips() -> void:`

---

### `ground_scatter_selftest.gd`

extends `SceneTree` · 110 lines

`godot/scripts/tools/ground_scatter_selftest.gd`

> R3D-SURFACES SM-2 — `GroundScatter`: the expansion of a scatter zone is deterministic, stays inside its zone, lies on the voxel lattice, honours the kind's scale range, the floor rules (no leaf in the desert) and the avoid mask, scales with density, and the section reaches the compiler on the real SURFACES_SCATTER map.

**Constants / tuning**
- `GroundScatterClass` = `preload("res://godot/scripts/geometry/ground_scatter.gd")`
- `SurfaceRulesClass` = `preload("res://godot/scripts/systems/surface_rules.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`

**Public API**
- `func spec_for_mix() -> Dictionary:`

---

### `half_thickness_selftest.gd`

extends `SceneTree` · 310 lines

`godot/scripts/tools/half_thickness_selftest.gd`

> MATERIALS_MASTER_PLAN M3-2b — half-thickness elements. Rodar: python3 tools/persistent/run_selftests.py --only half_thickness A normal wall is two voxels thick (D16): one storey-face on each of the two adjacent GUs. Fabric, cardboard, glass and plywood are HALF thickness — one face only. A glass window covers one face and leaves the opposite face empty inside the opening, which is what gives the reveal its depth. What this suite exists to catch, in order of how badly each would hurt: 1. THE CANONICALISATION TRAP. `Edge._init()` SWAPS gu_a and gu_b when the face points NW or NE. So a boolean "side_a" on the mapfile would mean different things for different walls depending on which way the author drew them — correct at the author's end, wrong after a normalisation nobody remembers. The side must be an ABSOLUTE GU CELL, and test 1 is the proof that it survives the swap where a boolean would not. 2. Exactly one slice is BORN. Not two-then-destroy-one: a DESTROYED voxel is a hole with soot and a history, an ABSENT one is geometry that never existed, and every census, D24's soot-from-absence derivation and PassageQuery read the difference. 3. The consumers tolerate a missing sibling — the shot ladder, the passage query, and the junction resolver, each of which reaches for "the other side" in its own way.

**Constants / tuning**
- `PassageQueryClass` = `preload("res://godot/scripts/geometry/passage_query.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_absolute_cell_survives_the_canonicalisation_swap() -> void:`
- `func test_only_one_slice_is_born() -> void:`
- `func test_full_thickness_is_unchanged_by_default() -> void:`
- `func test_sibling_lookup_returns_null_cleanly() -> void:`
- `func test_point_impact_terminates_without_a_sibling() -> void:`
- `func test_passage_opens_on_the_only_face() -> void:`
- `func test_junction_resolver_survives_a_half_thickness_edge() -> void:`

---

### `hud_seam_selftest.gd`

extends `Node` · 284 lines

`godot/scripts/tools/hud_seam_selftest.gd`

> UI-SPLIT-02 — the HUD seam between the engine and the design branch. What this pins is the CONTRACT, not the look: HudController must resolve every widget it needs out of the real godot/scenes/ui/hud.tscn, raise a signal for each interaction the engine acts on, and change the widgets when the engine asks. If that holds, the interface can be restructured on the design branch without the engine noticing — which is the whole reason the split exists. It is written against the REAL scene, deliberately. A fixture built here would be assembled from the node names this test already assumes, so it could not catch the failure that matters: someone renaming a node in hud.tscn and the engine silently losing a null @onready. Loading the shipped scene is what makes a rename fail HERE instead of on the Director's screen. RUNS AS A SCENE (TEST-DEBT-03): HudController reaches /root/Localization and calls tr(), so it needs autoloads, which exist only when a MAIN SCENE runs. run_selftests.py launches the sibling .tscn for exactly this reason. ⚠️ SceneTree.quit(code) is DEFERRED — every failing branch must `return` too, or a later quit(0) overwrites the failure's exit code.

**Constants / tuning**
- `HudControllerClass` = `preload("res://godot/scripts/controllers/hud_controller.gd")`
- `HUD_SCENE` = `"res://godot/scenes/ui/hud.tscn"`
- `RoomScript` = `preload("res://godot/scripts/world/room.gd")`

---

### `idle_acts_selftest.gd`

extends `SceneTree` · 48 lines

`godot/scripts/tools/idle_acts_selftest.gd`

> IdleActs selftest: every act once before any twice, never the same one twice running across a deck's edge, the same seed the same sequence.

**Constants / tuning**
- `IdleActsRef` = `preload("res://godot/scripts/geometry/idle_acts.gd")`

---

### `input_controller_selftest.gd`

extends `SceneTree` · 273 lines

`godot/scripts/tools/input_controller_selftest.gd`

> !/usr/bin/env -S /Applications/Godot.app/Contents/MacOS/Godot --headless --script INPUT-01-c Test: Verify InputController dispatches all 16 actions with real signal firing. Run: godot --headless --script godot/scripts/tools/input_controller_selftest.gd

**Constants / tuning**
- `InputControllerClass` = `preload("res://godot/scripts/world/controllers/input_controller.gd")`

**Public vars**
- `var test_passed: int = 0`
- `var test_failed: int = 0`
- `var action_expectations: Dictionary = { "ui_posture_lower": ["posture_lower_requested", []], "ui_posture_raise": ["posture_raise_requested", []], "ui_view_mode_dev": ["view_mode_requested", ["dev"]], "ui_view_mode_light": ["view_mode_requested", ["light"]], "ui_view_mode_heat": ["view_mode_requested", ["heat"]], "ui_peek": ["peek_initiated", []], "ui_move_up": ["movement_input_requested", [Vector2i.UP, false]], "ui_move_down": ["movement_input_requested", [Vector2i.DOWN, false]], "ui_move_left": ["movement_input_requested", [Vector2i.LEFT, false]], "ui_move_right": ["movement_input_requested", [Vector2i.RIGHT, false]], "debug_toggle_map_loader": ["debug_command_requested", ["toggle_map_loader"]], "debug_toggle_voxel_ruler": ["debug_command_requested", ["toggle_voxel_ruler"]], "debug_toggle_nudge_mode": ["debug_command_requested", ["toggle_nudge_mode"]], "debug_cycle_language": ["debug_command_requested", ["cycle_language"]], "debug_nudge_reset": ["debug_command_requested", ["nudge_reset"]], "debug_screenshot": ["screenshot_requested", []], }`

**Public API**
- `func test_all_actions_fire_signals() -> void:`
- `func test_screenshot_signal_firing(controller: Node, action: String, expected_signal: String, _expected_args: Array) -> void:`
- `func test_action_signal_firing(controller: Node, action: String, expected_signal: String, expected_args: Array) -> void:`
- `func assert_eq(actual: Variant, expected: Variant, message: String) -> void:`
- `func assert_true(condition: bool, message: String) -> void:`

---

### `iso_projection_selftest.gd`

extends `SceneTree` · 445 lines

`godot/scripts/tools/iso_projection_selftest.gd`

> IsoProjection selftest — the aiming overlays' geometry, checked against the REAL TileSet instead of against itself. Run: python3 tools/persistent/run_selftests.py --only iso_projection_selftest Why this file exists. T-BUBBLE's first pass sized the aim bubble with `max_ring * 112.0 * 3.0`, drew it as a circle over a 2:1 perimeter ellipse, and clamped the cursor with a third shape again. Nothing was wrong in a way a compiler could see; it was wrong in a way only the screen showed. Every claim IsoProjection makes is therefore asserted here, and test [1] asserts the two horizontal basis vectors against a real `TileSet` (isometric diamond-down, 256x128) itself — a self-comparison would pass no matter what the constants said.

**Constants / tuning**
- `EPS` = `0.0001`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_basis_matches_real_tileset() -> void:`
- `func test_ellipses_are_axis_aligned() -> void:`
- `func test_floor_ellipse_is_two_to_one() -> void:`
- `func test_dome_is_a_real_hemisphere() -> void:`
- `func test_arc_endpoints_seam_exactly() -> void:`
- `func test_projection_preserves_grid_distance() -> void:`
- `func test_dome_covers_three_by_three_gu() -> void:`
- `func test_throw_perimeter_lands_on_cell_centres() -> void:`
- `func test_throw_arc_goes_up() -> void:`
- `func test_throw_arc_is_ballistic() -> void:`
- `func test_silhouette_great_circle() -> void:`

---

### `liquid_fire_selftest.gd`

extends `SceneTree` · 205 lines

`godot/scripts/tools/liquid_fire_selftest.gd`

> liquid_fire_selftest — M6 F5: a flammable liquid on fire (`LiquidFire`). Headless: `godot --headless --script res://godot/scripts/tools/liquid_fire_selftest.gd` (the arbiter is `tools/persistent/run_selftests.py --only liquid_fire_selftest`).

---

### `liquid_guards_selftest.gd`

extends `SceneTree` · 129 lines

`godot/scripts/tools/liquid_guards_selftest.gd`

> M6 consolidation (2026-10-18) — the liquids' error protection: a malformed `gameplay` value is refused at load (loud, the key dropped, never a script error mid-step), and a body's plane survives bad map data (an oversized grid is cut, a zone that holds no cell and a grate off the body are said, NaN and negative numbers are neutralised), with every real liquid file loading clean. And the WATERFALL: on PIPE_LAB's layout read from voxels (a raised pipe over a dug channel) the water leaves the bore over a step and `FluidPlane.falls()` finds the fall at the mouth, and nowhere on a flat body.

**Constants / tuning**
- `RegistryClass` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `PlaneClass` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `FireClass` = `preload("res://godot/scripts/systems/liquid_fire.gd")`
- `FallsClass` = `preload("res://godot/scripts/geometry/liquid_falls3d.gd")`
- `WorldClass` = `preload("res://godot/scripts/tools/liquid_test_world.gd")`

---

### `liquid_registry_selftest.gd`

extends `SceneTree` · 65 lines

`godot/scripts/tools/liquid_registry_selftest.gd`

> M6 — `LiquidRegistry` and the `liquids` map section: every `liquids/*.json` loads clean, a placement's overrides win and are clamped, an unknown control / liquid is refused loudly, every control's range holds a value its own default uses, and PIPE_LAB's body reaches the compiler.

**Constants / tuning**
- `LiquidRegistryClass` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`

---

### `liquid_rules_selftest.gd`

extends `SceneTree` · 83 lines

`godot/scripts/tools/liquid_rules_selftest.gd`

> M6 F3-F6 — the liquids' RULES: the dose model (lethal in the deep, little on top, worse the longer), wading cost and blocked paths, the trap, a `LiquidField` lookup over a PIPE_LAB-like channel read from voxels, the player's valve, and a breach.

**Constants / tuning**
- `ExposureClass` = `preload("res://godot/scripts/systems/liquid_exposure.gd")`
- `FieldClass` = `preload("res://godot/scripts/systems/liquid_field.gd")`
- `PlaneClass` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `RegistryClass` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `WorldClass` = `preload("res://godot/scripts/tools/liquid_test_world.gd")`

---

### `liquid_status_selftest.gd`

extends `SceneTree` · 253 lines

`godot/scripts/tools/liquid_status_selftest.gd`

> M6 F5 — the per-liquid rules of 2026-10-18 as pure state, on the real liquid data and the real LIQUIDS_LAB map: the fire on the agent, the chill, the stain, the glow, the quicksand, a crust's plates, water that freezes, what a corrosive attacks, a body's own light and the tint byte.

**Constants / tuning**
- `StatusClass` = `preload("res://godot/scripts/systems/liquid_agent_status.gd")`
- `SurfaceClass` = `preload("res://godot/scripts/systems/liquid_surface_state.gd")`
- `CorrosionClass` = `preload("res://godot/scripts/systems/liquid_corrosion.gd")`
- `GlowClass` = `preload("res://godot/scripts/systems/liquid_glow.gd")`
- `ExposureClass` = `preload("res://godot/scripts/systems/liquid_exposure.gd")`
- `FieldClass` = `preload("res://godot/scripts/systems/liquid_field.gd")`
- `PlaneClass` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `RegistryClass` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `LightFieldClass` = `preload("res://godot/scripts/systems/lighting/voxel_light_field.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `WorldClass` = `preload("res://godot/scripts/tools/liquid_test_world.gd")`

---

### `liquid_test_world.gd`

extends `RefCounted` · 76 lines

`godot/scripts/tools/liquid_test_world.gd`

> LiquidTestWorld (2026-10-19) — the synthetic voxel worlds the liquid selftests build their bodies in, now that a body takes its shape from the world (`FluidContainer`) instead of a typed rectangle. Laid out as the game lays a map: the floor slabs at levels 78-79 (the floor top is 80), a pit dug `dig` levels with its bed at 79 - dig, a one-voxel divider from the bed to the floor top, a RAISED pipe standing on the floor (its bore's bottom 2 over the floor top, its roof 12 over that), a grating's bars. Positions in GU, the world's raw grid (no buffer: a selftest's own coordinates).

**Constants / tuning**
- `ContainerClass` = `preload("res://godot/scripts/systems/fluid_container.gd")`

**Public vars**
- `var solid: Dictionary = {}`

**Public API**
- `func is_solid(x: int, y: int, level: int) -> bool:`
- `func lay(box: Rect2i, pits: Array, dig: int = 4) -> void:`
- `func divider(x: int, y0: int, y1: int) -> void:`
- `func raised_pipe(x0: int, y0: int, y1: int) -> void:`
- `func bars(x0: int, x1: int, y: int) -> void:`
- `func body(seed: Vector2, fluidity: float, fluid: Dictionary = {}, brim_level: int = 80, cell: float = 0.5) -> Dictionary:`

---

### `lock_scene_selftest.gd`

extends `SceneTree` · 129 lines

`godot/scripts/tools/lock_scene_selftest.gd`

> LockScene selftest, on the game sets themselves: both Agents open the lock, from as near the door as the game has them and from further (MOVEMENT §11.3's I5). It begins and ends on how he stands, a foot is always planted while he steps, no knee nor shoe goes into the door, nothing jumps, each hand is where it was asked at the lock, its fingers close toward its palm, the tools reach the keyhole from them, and the cylinder falls back once and then goes round.

**Constants / tuning**
- `Scene` = `preload("res://godot/scripts/geometry/lock_scene.gd")`
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `HIGH` = `0.92 / 1.96`
- `PLACES` = `[0.306, 0.33, 0.408]`
- `MET` = `0.002`
- `SLIDE` = `0.004`
- `JUMP` = `0.03`
- `PICK` = `Vector2(0.03, 0.15)`
- `WRENCH` = `Vector2(0.085, 0.125)`
- `JOINTS` = `["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]`

---

### `map_layout_selftest.gd`

extends `SceneTree` · 225 lines

`godot/scripts/tools/map_layout_selftest.gd`

> CAPTURE_RAILS CR-1 — the map's anchors: `MapCompass` (derived from the rectangle), the `layout` section's validation (red on every kind of bad file, green on the shipped maps), the compile path on the REAL GLASS map (inner -> raw by the buffer, in MapCompiler only), `MapLayout.resolve()` for authored, derived and reserved names, the world conversion, the editor's mutation API and the round trip back to the file (`to_section()` == the section as authored), and the envelope file's warnings.

**Constants / tuning**
- `MapCompassClass` = `preload("res://godot/scripts/world/maps/map_compass.gd")`
- `MapLayoutClass` = `preload("res://godot/scripts/world/maps/map_layout.gd")`
- `MapEnvelopeClass` = `preload("res://godot/scripts/world/maps/map_envelope.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapSectionRegistryClass` = `preload("res://godot/scripts/world/maps/persistence/map_section_registry.gd")`
- `MapSectionsV1Class` = `preload("res://godot/scripts/world/maps/persistence/map_sections_v1.gd")`
- `MapFileServiceClass` = `preload("res://godot/scripts/world/maps/persistence/map_file_service.gd")`

---

### `map_lint.gd`

extends `SceneTree` · 58 lines

`godot/scripts/tools/map_lint.gd`

> map_lint.gd — Headless tool to validate all .map.json files Scans res://maps/ and user://maps/ for *.map.json files, loads each through MapFileService with full registry, and reports pass/fail with error details. Exit code: 0 if all pass, 1 if any fail.

**Public vars**
- `var MapSectionRegistryClass = preload("res://godot/scripts/world/maps/persistence/map_section_registry.gd")`
- `var MapSectionsV1Class = preload("res://godot/scripts/world/maps/persistence/map_sections_v1.gd")`
- `var MapFileServiceClass = preload("res://godot/scripts/world/maps/persistence/map_file_service.gd")`

---

### `mapfile_roundtrip_selftest.gd`

extends `SceneTree` · 424 lines

`godot/scripts/tools/mapfile_roundtrip_selftest.gd`

> mapfile_roundtrip_selftest.gd — Comprehensive round-trip and migration testing Tests: 1. Basic round-trip: save spec -> load -> verify structural equality 2. Tolerant round-trip: unknown section preservation (M3) 3. Migration RED (missing migration fails loudly) + GREEN (migration present succeeds)

**Public vars**
- `var MapSectionRegistryClass = preload("res://godot/scripts/world/maps/persistence/map_section_registry.gd")`
- `var MapSectionsV1Class = preload("res://godot/scripts/world/maps/persistence/map_sections_v1.gd")`
- `var MapFileServiceClass = preload("res://godot/scripts/world/maps/persistence/map_file_service.gd")`

---

### `material_reform_selftest.gd`

extends `SceneTree` · 179 lines

`godot/scripts/tools/material_reform_selftest.gd`

> E-MAT — material reform selftest (EXPLOSION_REBUILD_MASTER_PLAN Task 1a, D19/D20/D21, 2026-08-06). Rodar: godot --headless --script res://godot/scripts/tools/material_reform_selftest.gd Proves the two halves of the reform independently: 1. BEHAVIOR is unified — one row per material (MaterialRegistry + MaterialResistanceTable), the old duplicate `ground_concrete` row is gone, not merely shadowed. 2. The has_facade FLAG is the contract — D34/E-SEAM-01 (Director, 2026-08-08) made texture identity follow the MATERIAL, not the surface (**reversing D20's original answer**): `has_facade == true` -> wall, roof and floor share one `facade_<id>`; `has_facade == false` -> organic ground (the photographic `slab_<id>` exception). This test pins the flag in the data. R3D-END END-4: the tests that drove the compositor (the shared modulate, the two families baked in one session, the mirrored vertical repeat, the roof/floor spec merge) went with it, and so did the generic-atlas half of test 8. R3D-END cleanup (2026-09-26): `BakePolicy` (the policy that turned the flag into a texture id) and the voxel atoms were retired, so test 3 keeps only the flag and test 8 lost its canonical-atom checks (the alias, the alpha, the identity). Every expectation is computed independently (own expected values), never read back from the code under test.

**Constants / tuning**
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`
- `MaterialResistanceTableClass` = `preload("res://godot/scripts/systems/destruction/material_resistance_table.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_1_one_registered_row_per_material() -> void:`
- `func test_2_old_duplicate_row_is_gone_not_shadowed() -> void:`
- `func test_3_has_facade_flags_are_the_contract() -> void:`
- `func test_8_earth_is_a_buildable_material() -> void:`

---

### `material_rows_selftest.gd`

extends `SceneTree` · 80 lines

`godot/scripts/tools/material_rows_selftest.gd`

> SECONDARY MATERIALS (2026-10-18) — `MaterialRows`: a row that `inherits` a primary takes every column it does not set, never the texture columns; a missing primary and a cycle are loud; and on the real catalogue `iron_bar` is `steel_dark` to destruction and its own art to the renderer.

**Constants / tuning**
- `MaterialRowsClass` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`
- `ResistanceClass` = `preload("res://godot/scripts/systems/destruction/material_resistance_table.gd")`

---

### `material_tints_selftest.gd`

extends `SceneTree` · 47 lines

`godot/scripts/tools/material_tints_selftest.gd`

> R3D-SURFACES `material_tints` (per-map colour of a material): the albedo -> base_color conversion on real rows, the section through FileMapSource and MapCompiler on the real SURFACES_GALLERY map, and a malformed tint being refused.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`

---

### `material_tree_selftest.gd`

extends `SceneTree` · 243 lines

`godot/scripts/tools/material_tree_selftest.gd`

> ASSET_TREE_REFORM — the invariant the per-material tree makes possible. Rodar: python3 tools/persistent/run_selftests.py --only material_tree WHY THIS TEST EXISTS, stated as the bug it would have caught. Before 2026-08-21 a material's art was scattered across four flat directories, so "does concrete have everything it needs" could only be answered by grepping four folders and knowing which files each one owed. `glass` sat in `BASE_MATERIALS` and NOT in `BakeCompositor.VOXEL_MATERIALS` for months and nothing saw it, because no glass block had ever been placed — the moment one was, B6 fired with `voxel_glass.png` on disk the whole time. One folder per material turns that into a structural question, and this is the test that asks it: 1. every REGISTERED material has a folder; 2. every FOLDER is a registered material (no orphan art nothing can reach); 3. every material that claims `has_facade` has its facade file; 4. every material in `IMPACT_DECAL_MATERIALS` has a complete decal family. Deliberately reads the REAL tree and the REAL registry, not a fixture: the property under test is that the two agree on this machine, right now.

**Constants / tuning**
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `MATERIALS_ROOT` = `"res://ASSETS/materials"`
- `GENERIC_DIR` = `"_generic"`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_every_registered_material_has_a_folder(registered: Array, folders: Array[String]) -> void:`
- `func test_every_folder_is_a_registered_material(registered: Array, folders: Array[String]) -> void:`
- `func test_facade_materials_have_their_facade(registry, registered: Array) -> void:`
- `func test_photo_surfaces_have_their_plane(registry, registered: Array) -> void:`
- `func test_decal_materials_have_a_complete_family() -> void:`

---

### `negative_storey_selftest.gd`

extends `SceneTree` · 156 lines

`godot/scripts/tools/negative_storey_selftest.gd`

> DESTRUCTION_MASTER_PLAN D17/D18 — negative storey selftest. Rodar: godot --headless --script res://godot/scripts/tools/negative_storey_selftest.gd Proves the floor can live at negative levels without disturbing the existing (positive) wall/block/prop pipeline at all — D17's whole claim. R3D-END (END-1): [4] and [5] (register_block_levels() / register_slab() placed cells) went with the 2D board (it read placed TILES; no tile is written any more). END-4: [6] (`_set_voxel_cell()` on an unensured level) went with the placement. The rest stays until END-6 turns the level layers into arithmetic.

**Constants / tuning**
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_negative_layer_creation_and_lookup() -> void:`
- `func test_negative_level_position_and_zindex_formula() -> void:`
- `func test_lazy_not_contiguous() -> void:`

---

### `neon_flicker_selftest.gd`

extends `SceneTree` · 187 lines

`godot/scripts/tools/neon_flicker_selftest.gd`

> NEON-FLICKER-01 — LightSource flicker selftest. Rodar: godot --headless --script res://godot/scripts/tools/neon_flicker_selftest.gd The flicker is a TIME-SHAPED effect: no screenshot can show that a lamp stays lit longer than it stays dark, or that its dark stretches arrive in irregular bursts instead of on a metronome. So the shape is measured here, by driving the real update_temporal_state() at a real frame delta and reading the resulting energy trace — the same call room._process() makes every frame. The repaint-rate test is not decoration: every energy change schedules an incremental relight of the lamp's GUs (room._update_temporal_lights), so an over-eager flicker is a performance bug, not just a look. That ceiling is what keeps this effect event-driven instead of per-frame analog.

**Constants / tuning**
- `FRAME_DELTA` = `1.0 / 60.0`
- `SIM_SECONDS` = `120.0`
- `INTERVAL` = `0.6`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_lit_far_longer_than_dark() -> void:`
- `func test_durations_are_varied_not_binary() -> void:`
- `func test_dark_arrives_in_bursts() -> void:`
- `func test_deterministic_per_light_identity() -> void:`
- `func test_repaint_rate_stays_sane() -> void:`

---

### `occlusion_set_selftest.gd`

extends `SceneTree` · 313 lines

`godot/scripts/tools/occlusion_set_selftest.gd`

> OCC-01: Occlusion Set — Headless Test Usage: godot --headless --script godot/scripts/tools/occlusion_set_selftest.gd TEST-DEBT-01 (2026-09-01): renamed from `occlusion_set_test.gd` into the `*_selftest.gd` glob, so `run_selftests.py` — the arbiter — actually runs it. The `class_name OcclusionSetTest` it used to declare went with the rename: no caller ever used it, no sibling selftest declares one, and a global class name on a `--script` entry point only buys a "hides a global script class" parse error the moment the file moves.

**Constants / tuning**
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `OcclusionSetMod` = `preload("res://godot/scripts/systems/occlusion_set.gd")`
- `FIXTURE_LEVELS` = `6`

---

### `occlusion_view_selftest.gd`

extends `SceneTree` · 105 lines

`godot/scripts/tools/occlusion_view_selftest.gd`

> R3D-ROT — the cutaway under a view is the cutaway of the TURNED world. Run: python3 tools/persistent/run_selftests.py --only occlusion_view_selftest The claim: `OcclusionSet` keyed in BASE coordinates with `view = E` gives exactly what the same set gives in the N view over the map turned a quarter turn (cells, agent and size), once its columns are turned back. Asserted for E, S and W, on a fixture with both near and far columns around the agent, comparing every column's ring and level span. A pillar in front of the agent from the east is NOT in front of him from the north, so a view the set ignores fails it.

**Constants / tuning**
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `OcclusionSetMod` = `preload("res://godot/scripts/systems/occlusion_set.gd")`
- `FIXTURE_LEVELS` = `6`
- `GU_SIZE` = `Vector2i(20, 12)`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `paint_palette_selftest.gd`

extends `SceneTree` · 74 lines

`godot/scripts/tools/paint_palette_selftest.gd`

> PaintPalette selftest — a surface declared `material@paint` wears that paint, and `repaint()` recolours exactly those. Run: python3 tools/persistent/run_selftests.py --only paint_palette_selftest

**Constants / tuning**
- `GRENADE` = `"res://ASSETS/ISOMETRIC/source_assets/imported_models/quaternius_grenade/Grenade.glb"`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `pane_frame_selftest.gd`

extends `SceneTree` · 34 lines

`godot/scripts/tools/pane_frame_selftest.gd`

> ROOF RF-1 step 3b (2026-10-11) — `PaneFrame`: a cell and its pane coordinates go there and back for every face (the four vertical faces and the skylight's HORIZONTAL), u / v are the axes the glass code always used for a vertical pane (run, level), and a skylight's are (x, y) at a fixed level.

**Constants / tuning**
- `PaneFrameRef` = `preload("res://godot/scripts/systems/destruction/pane_frame.gd")`

---

### `panel_base_selftest.gd`

extends `SceneTree` · 177 lines

`godot/scripts/tools/panel_base_selftest.gd`

> !/usr/bin/env -S /Applications/Godot.app/Contents/MacOS/Godot --headless --script PANEL-01 Test: Standalone verification of PanelBase and WindowBase functionality. Run: godot --headless --script godot/scripts/tools/panel_base_selftest.gd

**Constants / tuning**
- `PanelBaseClass` = `preload("res://godot/scripts/ui/panel_base.gd")`
- `WindowBaseClass` = `preload("res://godot/scripts/ui/window_base.gd")`

**Public vars**
- `var test_passed: int = 0`
- `var test_failed: int = 0`

**Public API**
- `func test_panel_base() -> void:`
- `func test_window_base() -> void:`
- `func test_background_swap_simple() -> void:`
- `func assert_eq(actual: Variant, expected: Variant, message: String) -> void:`
- `func assert_true(condition: bool, message: String) -> void:`

---

### `particle_space_selftest.gd`

extends `SceneTree` · 224 lines

`godot/scripts/tools/particle_space_selftest.gd`

> Particle-space selftest — RENDER3D R3D-4e-1. Run: python3 tools/persistent/run_selftests.py --only particle_space_selftest The claim under test is the one the whole of R3D-4e rests on: a particle carried into the world by `ParticleMath` projects, through the REAL board camera's own projection, to the pixel its 2D simulation put it on. If that holds, moving the VFX into 3D changes their depth and nothing else. The projection is asked of a real `Camera3D` configured the way `Board3DLive._make_camera()` configures it — a self-comparison against `ParticleMath` would pass whatever the constants said.

**Constants / tuning**
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `QuadField3DRef` = `preload("res://godot/scripts/geometry/quad_field3d.gd")`
- `CircleField3DRef` = `preload("res://godot/scripts/geometry/circle_field3d.gd")`
- `PPU` = `256.0 / sqrt(2.0)`
- `EPS_PX` = `0.05`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_displacement_projects_to_the_same_pixels() -> void:`
- `func test_rise_is_world_up() -> void:`
- `func test_origin_from_floor_reads_the_height() -> void:`
- `func test_field_buffer_layout() -> void:`
- `func test_field_survives_an_empty_frame() -> void:`
- `func test_line_ends_land_on_their_pixels() -> void:`
- `func test_rotated_chip_corners_land_on_their_pixels() -> void:`

---

### `passage_query_selftest.gd`

extends `SceneTree` · 414 lines

`godot/scripts/tools/passage_query_selftest.gd`

> MATERIALS_MASTER_PLAN M3-2 — PassageQuery selftest. Rodar: python3 tools/persistent/run_selftests.py --only passage_query Synthetic fixtures only (a hand-built Edge through SliceGenerator), the same discipline as blast_calculator_selftest.gd. What it pins is the RULE, which is the part that has already been read wrong three times: - the unit that stacks is the STOREY, not the voxel level (M3-0); - BOTH storey-faces of a pair must be clear, not either one; - STANDING needs two STACKED storeys, not two clear ones anywhere; - "both" means "every face that EXISTS", which is what half-thickness elements will need (M3-2b) and what makes this query survive them.

**Constants / tuning**
- `PassageQueryClass` = `preload("res://godot/scripts/geometry/passage_query.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_intact_wall_is_no_passage() -> void:`
- `func test_one_side_clear_is_not_a_passage() -> void:`
- `func test_both_sides_of_one_storey_is_crouch() -> void:`
- `func test_two_stacked_storeys_is_standing() -> void:`
- `func test_two_unstacked_storeys_is_only_crouch() -> void:`
- `func test_incomplete_destruction_still_opens_a_passage() -> void:`
- `func test_the_criterion_is_the_amount_not_the_shape() -> void:`
- `func test_survivors_inside_the_opening_are_scenery() -> void:`
- `func test_standing_needs_the_two_runs_to_OVERLAP() -> void:`
- `func test_half_thickness_edge_opens_on_its_only_face() -> void:`
- `func test_clear_storeys_reports_where_ascending() -> void:`
- `func test_glass_blocks_the_body_until_it_breaks() -> void:`

---

### `pick_scene_selftest.gd`

extends `SceneTree` · 111 lines

`godot/scripts/tools/pick_scene_selftest.gd`

> PickScene selftest, on the game sets themselves: both Agents take a thing from the floor and from tables of several heights, near and far (MOVEMENT §11.3's I6). It begins and ends on how he stands, his hand is on the thing as it closes, his feet stay where they are planted and out of the table and the floor, his knees and hips too, and nothing jumps.

**Constants / tuning**
- `Pick` = `preload("res://godot/scripts/geometry/pick_scene.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `PackDraw` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `M` = `1.96`
- `HALF` = `0.03`
- `TABLES` = `[Vector2(0.306, 0.8), Vector2(0.306, 1.0), Vector2(0.45, 0.8), Vector2(0.561, 0.8), Vector2(0.653, 0.8), Vector2(0.653, 1.0), Vector2(0.714, 0.8)]`
- `MET` = `0.002`
- `REACHED` = `0.004`
- `SLIDE` = `0.003`
- `JUMP` = `0.03`
- `JOINTS` = `["Hips", "Head", "RightForeArm", "RightHand", "LeftForeArm", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End", "RightToe_End"]`

---

### `press_scene_selftest.gd`

extends `SceneTree` · 98 lines

`godot/scripts/tools/press_scene_selftest.gd`

> PressScene selftest, on the game sets themselves: both Agents push a button at every height he reaches on his feet, on a wall as near as they are and on one a voxel further (MOVEMENT §11.3's I1). It begins and ends on how he stands, the fingertip is on the button as it goes in and never in the wall, his feet stay where they are planted, and nothing jumps.

**Constants / tuning**
- `Press` = `preload("res://godot/scripts/geometry/press_scene.gd")`
- `Bodies` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `M` = `1.96`
- `HEIGHTS` = `[1.1, 1.25, 1.45, 1.68]`
- `WALLS` = `[0.306, 0.408]`
- `DEEP` = `0.021`
- `TRAVEL` = `0.007`
- `MET` = `0.002`
- `TIP` = `0.006`
- `SLIDE` = `0.002`
- `JUMP` = `0.035`
- `JOINTS` = `["Hips", "Head", "RightForeArm", "RightHand", "RightHandIndex4", "LeftHand", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "LeftToe_End"]`

---

### `project_lint_validator.gd`

extends `SceneTree` · 88 lines

`godot/scripts/tools/project_lint_validator.gd`

> PROJECT_LINT_VALIDATOR — Full-project GDScript parse check Walks res://godot/scripts/ and loads every .gd file, collecting parse errors

**Public vars**
- `var parse_errors: PackedStringArray = []`
- `var files_checked: int = 0`
- `var all_gd_files: PackedStringArray = []`
- `var failed_files: PackedStringArray = []`

---

### `prop_01_selftest.gd`

extends `Node` · 318 lines

`godot/scripts/tools/prop_01_selftest.gd`

> PROP-01 Acceptance Tests Tests the PropDef/PropRegistry/voxel prop rendering system TEST-DEBT-03 (2026-09-01) — RUNS AS A SCENE, not as a `--script` SceneTree. That is the whole point: criterion 7 reaches `MapCatalog.get_spec()`, which routes through `Registries.ensure_file_map_source()`, and `Registries` is an AUTOLOAD. Godot registers autoload names as parse-time globals and adds their nodes only when a MAIN SCENE runs — a `--script` run does neither, so this file used to fail to load outright (`Compile Error: Identifier not found: Registries` from map_catalog.gd) and criterion 7 could only ever SKIP itself. Launched as `res://godot/scripts/tools/prop_01_selftest.tscn` the autoloads are real, and run_selftests.py knows to invoke a `*_selftest.tscn` that way. Measured: the probe that settled it printed `VersionInfo global: true`.

**Public vars**
- `var PropDefClass`
- `var PropRegistryClass`
- `var MapCompilerClass`
- `var FileMapSourceClass`
- `var MapCatalogClass`
- `var VoxelBoardClass`

**Public API**
- `func test_criterion_1_propdef_from_json() -> void:`
- `func test_criterion_2_propregistry_override() -> void:`
- `func test_criterion_4_mapcompiler_voxel_props() -> void:`
- `func test_criterion_5_file_map_source_round_trip() -> void:`
- `func test_criterion_6_invariants_check() -> void:`
- `func test_criterion_7_non_regression() -> void:`

---

### `prop_fragment_sim_selftest.gd`

extends `SceneTree` · 400 lines

`godot/scripts/tools/prop_fragment_sim_selftest.gd`

> Selftest — PropFragmentSim (PROPS_TIER4_PLAN P2): a voxelized prop falls, is carved by the blast, piles up and slumps, deterministically and in simulated time. Synthetic table (boxes), no ASSETS needed.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `prop_model_path_selftest.gd`

extends `SceneTree` · 61 lines

`godot/scripts/tools/prop_model_path_selftest.gd`

> AUDIT 2026-10-07 — a prop's `model` is loaded with `load()` + `instantiate()` (`PropModelFit`), and `PropRegistry` reads prop JSON from `user://props/` too. A scene there can carry an embedded GDScript, so a player-supplied prop could run code (PROP_PIPELINE_PLAN: a player's file never goes through `ResourceLoader`). The loader must refuse anything but a shipped glTF/GLB under `res://`, and must refuse it BEFORE loading. The attack here is real: a `.tscn` in `user://` whose script raises a flag in `_init()`.

**Constants / tuning**
- `PropModelFitClass` = `preload("res://godot/scripts/geometry/prop_model_fit.gd")`
- `EVIL_PATH` = `"user://selftest_prop_model_path.tscn"`
- `FLAG` = `&"selftest_prop_model_path_ran"`
- `SHIPPED_MODEL` = `"res://ASSETS/props/wooden_table_02/wooden_table_02_1k.gltf"`

---

### `prop_shadow_selftest.gd`

extends `SceneTree` · 108 lines

`godot/scripts/tools/prop_shadow_selftest.gd`

> Selftest — PropShadow (PROPS_TIER4_PLAN P6): a voxel set becomes a soft floor shadow, thrown along the key light, deterministic.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `prop_slot_selftest.gd`

extends `SceneTree` · 156 lines

`godot/scripts/tools/prop_slot_selftest.gd`

> Selftest — slots, several models per slot, the validator and the fallback chain (PROP_PIPELINE_PLAN PP1, `ACTOR` D66/D69). In-memory registry and box models only (no disk, no ASSETS, no autoload).

**Constants / tuning**
- `FAMILIES` = `{"wood": "wood", "plywood": "wood", "metal": "metal", "rubber": "rubber", "generic": "generic", "glass": "glass"}`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `prop_voxelizer_selftest.gd`

extends `SceneTree` · 205 lines

`godot/scripts/tools/prop_voxelizer_selftest.gd`

> Selftest — PropVoxelizer (PROPS_TIER4_PLAN P1): a model keeps its SHAPE when it becomes board voxels. Synthetic meshes only (a table built from boxes), so it runs on a clone without the local-only ASSETS.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `registry_load_errors_selftest.gd`

extends `SceneTree` · 86 lines

`godot/scripts/tools/registry_load_errors_selftest.gd`

> AUDIT 2026-10-07 — the catalogues read their rows through `JsonFile`: a row that does not parse, has no `id`, or carries a vector field of the wrong shape is reported WITH its path (push_error + the registry's `load_errors`), never dropped in silence; a bomb past `BombDef.MAX_RING` is cut, loudly. Red before this: a broken `user://bombs/*.json` printed only Godot's path-less "Parse JSON failed. Error at line 0", and an id-less row printed nothing. (1) the SHIPPED data loads with zero errors in every catalogue; (2) broken user-tier rows are each reported and the good rows survive.

---

### `resolver_hardening_selftest.gd`

extends `SceneTree` · 527 lines

`godot/scripts/tools/resolver_hardening_selftest.gd`

> BAKE-08: Resolver Integration Hardening End-to-end resolver tests with live user:// content. Exercises corrupt-file handling, oversized files, dimension mismatches, and tier fallback. All tiers (USER, DEFAULT, NONE) validated with console evidence.

**Constants / tuning**
- `TEST_USER_DIR` = `"user://resolver_test/"`
- `TEST_DEFAULT_DIR` = `"user://resolver_test_defaults/"`
- `TEX_AUTHORING_N` = `16`

**Public vars**
- `var TextureResolverClass = preload("res://godot/scripts/systems/texture_resolver.gd")`
- `var GeometryCoordsClass = preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `var test_passed = 0`
- `var test_failed = 0`

---

### `roof_bake_selftest.gd`

extends `SceneTree` · 124 lines

`godot/scripts/tools/roof_bake_selftest.gd`

> ROOF-BAKE-01/02 — roof/ceiling baked-surface selftest. Rodar: godot --headless --script res://godot/scripts/tools/roof_bake_selftest.gd R3D-END END-4: the compositor and the baked lookup are gone, and with them criteria [1]-[3] (the roof page family, the resolved atoms, pixel continuity and isotropy of the placed atoms) and [4] (END-1). What survives is the data contract: 5. ROTATION (02a): building the E view puts a roof Slab of the right material at every block's ROTATED position The expectation is re-derived locally (own rotation math), never read back from the code under test.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_5_roofs_follow_structures() -> void:`

---

### `roof_entity_selftest.gd`

extends `SceneTree` · 231 lines

`godot/scripts/tools/roof_entity_selftest.gd`

> R3D-7 — the free-standing `roofs` entity, end to end on the real OCCLUSION_ROOM map: FileMapSource reads the section, MapCompiler forwards `roof_instances` offset by the board buffer, and RoomBuilder turns it into two CEILING slabs per GU at the height it names, through the same code a block's roof uses, with NO walls beneath it. (The E/S/W layout-rotation checks went 2026-11-11, HERITAGE T1: rotation is camera-only since R3D-ROT and the game never rotates a layout.)

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

---

### `roof_integration_selftest.gd`

extends `SceneTree` · 268 lines

`godot/scripts/tools/roof_integration_selftest.gd`

> DESTRUCTION D1-ROOF — real map roof integration selftest. Rodar: godot --headless --script res://godot/scripts/tools/roof_integration_selftest.gd Drives the REAL RoomBuilder.build_from_layout() against the REAL PLAYGROUND map (FileMapSource + MapCompiler, the exact path room.gd::load_map() uses) and confirms real roofs land above the real concrete/stone/wood/metal blocks it actually contains (maps/PLAYGROUND.map.json's "blocks" section).

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_real_playground_blocks_get_real_roofs() -> void:`

---

### `roof_light_selftest.gd`

extends `SceneTree` · 109 lines

`godot/scripts/tools/roof_light_selftest.gd`

> ROOF R-D1 / R-D3 / R-D4 (ROOF_MASTER_PLAN, 2026-10-11) — a lamp ABOVE a roof reaches the cells under it only through the roof's transmission at each voxel column: a hole lets it through whole, intact glass a restricted share, an opaque roof nothing; a lamp BELOW the roof is untouched; a map with no roofs is unchanged; the per-cell and the byte-map (map-wide) paths agree; and a change to a roof voxel makes its column below stale.

**Constants / tuning**
- `VLF` = `preload("res://godot/scripts/systems/lighting/voxel_light_field.gd")`
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`
- `FLOOR_CELLS` = `[Vector2i(10, 12), Vector2i(11, 12), Vector2i(12, 12), Vector2i(13, 12), Vector2i(14, 12), Vector2i(15, 12)]`
- `UNDER_ROOF` = `Vector2i(12, 12)`
- `UNDER_HOLE` = `Vector2i(14, 12)`

---

### `roof_occlusion_selftest.gd`

extends `SceneTree` · 204 lines

`godot/scripts/tools/roof_occlusion_selftest.gd`

> R3D-7 — the roof half of the occlusion set: a roof an origin stands UNDER opens by ADJACENCY of its slabs, the way a wall opens by adjacency of its edges (Director, 2026-09-20). Reach ROOF_REACH (6) slabs from the slab above the origin, the last ROOF_FADE (2) fading (rings 1 and 2); everything nearer is ring 0. Corner-touching slabs count as adjacent (square rings). A roof nobody stands under stays solid. Every fixture is real: Slabs from SlabGenerator in a SlabRegistry, handed to OcclusionSet.recompute() exactly as room.gd hands them (CEILING slabs only), and the assertions read the cells the set itself returns. RED-BEFORE-GREEN is built in: with the old stripe rule (reveal only within MAX_RING = 2 of the origin's x+y) the slab 3 away is NOT revealed, so test [1] fails; with reach 3 the slab 5 away is revealed and test [2] fails.

**Constants / tuning**
- `GeometryCoordsMod` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `OcclusionSetMod` = `preload("res://godot/scripts/systems/occlusion_set.gd")`

---

### `roof_sheet_release_selftest.gd`

extends `SceneTree` · 278 lines

`godot/scripts/tools/roof_sheet_release_selftest.gd`

> Selftest — RoofSheetRelease on the REAL ROOF_LAB map (ROOF_MASTER_PLAN v0.28): room C's FABRIC awning is found whole, held where its two back walls are and free where nothing stands, and the sheet it becomes falls the way the lab's awning did. A synthetic fixture cannot answer this: the first capture of the feature had the awning on the board's own exterior wall (held on three sides, so it hung flat), which only the real data showed.

**Constants / tuning**
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `roof_slab_selftest.gd`

extends `SceneTree` · 308 lines

`godot/scripts/tools/roof_slab_selftest.gd`

> DESTRUCTION_MASTER_PLAN — roof/ceiling ("laje") geometry selftest. Rodar: godot --headless --script res://godot/scripts/tools/roof_slab_selftest.gd Proves the "2+ levels, ALL destructible, existing wall material" roof model this session's Director asked for: unlike the floor (1 destructible Slab + 7 fixed non-Slab levels, D13), a roof is N independent Slabs, one per level, each fully destructible — falls out of calling the EXISTING SlabGenerator N times, zero new geometry classes needed. No bake system involved yet (Director's call: geometry first, bake as a later experiment) — register_slab_solid() places one fixed wall material per voxel, the same way register_block_levels() already does for a whole block, just through Slab/Voxel so every level is independently dirty-tracked.

**Constants / tuning**
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `CEILING_LEVEL` = `GeometryCoordsClass.PLAYABLE_LEVEL + GeometryCoordsClass.LEVELS_PER_STOREY`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_multi_level_roof_is_n_independent_slabs() -> void:`
- `func test_render_slab_solid_uses_fixed_material_no_hash() -> void:`
- `func test_each_roof_level_independently_destructible() -> void:`
- `func test_roof_positioned_above_a_block_uses_the_blocks_own_material() -> void:`
- `func test_border_expands_footprint_to_10x10_offset_by_minus_one() -> void:`
- `func test_border_per_side_zero_skips_that_side_only() -> void:`
- `func test_adjacent_multi_gu_roofs_do_not_self_overlap() -> void:`

---

### `save_state_file_selftest.gd`

extends `SceneTree` · 36 lines

`godot/scripts/tools/save_state_file_selftest.gd`

> AUDIT 2026-10-07 — the checkpoint save is written through `SaveState.write_text_atomic()`: a sibling `.tmp` renamed over the old file, so a kill mid-write never leaves a truncated save (the checkpoint is the only state that survives the app being killed).

**Constants / tuning**
- `SaveStateClass` = `preload("res://godot/scripts/systems/save_state.gd")`
- `PATH` = `"user://selftest_save_state_file.json"`

---

### `save_state_selftest.gd`

extends `SceneTree` · 278 lines

`godot/scripts/tools/save_state_selftest.gd`

---

### `scenario_draw_selftest.gd`

extends `SceneTree` · 34 lines

`godot/scripts/tools/scenario_draw_selftest.gd`

> ScenarioDraw — waiting for a drawn frame always returns: in at most WAIT_FRAMES + a few process frames, whether or not the engine draws (the headless dummy renderer and an occluded window both draw nothing). A forced draw is announced by a warning, never silent.

**Constants / tuning**
- `ScenarioDrawClass` = `preload("res://godot/scripts/systems/scenario_draw.gd")`

---

### `scenario_selftest.gd`

extends `Node` · 165 lines

`godot/scripts/tools/scenario_selftest.gd`

> TEL-06a Test: the scenario format. ⚠️ RUNS AS A SCENE — `scenario_runner.gd` names the `Telemetry` autoload, which exists as a global only when a MAIN SCENE runs (see `dev_flags_selftest`). ⚠️ `SceneTree.quit(code)` is DEFERRED, so every failing branch also returns. WHAT THIS PINS: 1. A realistic zoom ladder parses into exactly the steps written, arguments typed (a zoom is a float, a GU is a Vector2i), newlines and a trailing `;` tolerated. 2. **One bad step rejects the whole scenario**, and the error names the step. The failure this prevents is quiet: a `zoom` that is skipped leaves every later window measuring the previous zoom under a mark naming a new one. 3. Each argument check refuses the input it exists for — not merely "some garbage" (assert identity, not absence). `run()` needs a Room, so it is exercised on the real path, not here.

**Constants / tuning**
- `ScenarioRunnerClass` = `preload("res://godot/scripts/systems/scenario_runner.gd")`

---

### `search_scene_selftest.gd`

extends `SceneTree` · 160 lines

`godot/scripts/tools/search_scene_selftest.gd`

> SearchScene selftest, on the game sets themselves: both Agents search every kind of body, in every way a guard is knocked out now, into the pocket and into the pack (MOVEMENT §11.3's I5). The scene begins and ends on the poses the game has around it, no planted foot slides, nothing jumps, the Agent's hands get to him, and the man lies in the end as he lay before. `DETAIL=1` in the environment prints a line per case.

**Constants / tuning**
- `Tie` = `preload("res://godot/scripts/geometry/search_scene.gd")`
- `PackDraw` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FALLS` = `["choke_guard", "choke_guard_side", "choke_guard_side_r", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6", "club_ko_front", "club_ko_front_2", "club_ko_front_3"]`
- `BODIES` = `[["male", 1.0], ["male", 1.1], ["female", 1.0]]`
- `CM` = `196.0`
- `MET` = `2.5`
- `SLIDE` = `0.6`
- `JUMP` = `20.0`
- `REACH` = `6.0`
- `STAYS` = `0.5`
- `LOW_MOST` = `90.0`
- `COVERED` = `6.0`

---

### `shot_projectiles_selftest.gd`

extends `SceneTree` · 62 lines

`godot/scripts/tools/shot_projectiles_selftest.gd`

> MOVEMENT §11.6 step 5 (2026-11-17) — ShotProjectiles3D's record: a stuck body round-trips through the save, a body whose voxel is destroyed falls to the floor and lies level (its record follows, its host is gone), another voxel's destruction leaves it alone, and below the device's density the record is kept while nothing is drawn. WHY a selftest: on PLAYGROUND no blast or shot in reach takes the dart's own voxel (measured 2026-11-17: the signal arrives with the same key form, the voxels it named were 1 to 6 apart), so the fall is pinned here.

**Constants / tuning**
- `ShotProjectilesRef` = `preload("res://godot/scripts/geometry/shot_projectiles3d.gd")`

---

### `slab_geometry_selftest.gd`

extends `SceneTree` · 244 lines

`godot/scripts/tools/slab_geometry_selftest.gd`

> DESTRUCTION_MASTER_PLAN D1/Part 1 — Slab container selftest. Rodar: godot --headless --script res://godot/scripts/tools/slab_geometry_selftest.gd Mirrors the Slice/EdgeRegistry contract Slab is built to match: dirty-count propagation from Voxel, clear-all, and the TIC-skip shape (dirty_slabs() returns only what's actually dirty, empty means truly free).

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_slab_identity_and_voxel_count() -> void:`
- `func test_voxel_dirty_propagates_to_slab() -> void:`
- `func test_clear_all_dirty_resets_count_and_flags() -> void:`
- `func test_voxel_reuse_across_slice_and_slab() -> void:`
- `func test_registry_dirty_skip_contract() -> void:`

---

### `slab_render_selftest.gd`

extends `SceneTree` · 119 lines

`godot/scripts/tools/slab_render_selftest.gd`

> DESTRUCTION_MASTER_PLAN Part 2 — consumer wave selftest. Rodar: godot --headless --script res://godot/scripts/tools/slab_render_selftest.gd Proves SlabGenerator builds real Voxels and that the floor's two Slabs are independent containers. R3D-END: the three tests that read the TILE each voxel was placed as (the earth-variant hash round trip, the re-render idempotence, the carved floor-dent asset) went with the 2D board; the 3D board draws the store, not those tiles.

**Constants / tuning**
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_slab_generator_produces_64_voxels() -> void:`
- `func test_d13_two_layer_floor_independent_containers() -> void:`

---

### `slice_geometry_selftest.gd`

extends `SceneTree` · 189 lines

`godot/scripts/tools/slice_geometry_selftest.gd`

**Constants / tuning**
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `EdgeExtractorClass` = `preload("res://godot/scripts/geometry/edge_extractor.gd")`

---

### `sneak_gait.gd`

extends `SceneTree` · 739 lines

`godot/scripts/tools/sneak_gait.gd`

> sneak_gait — the Agent's STEALTH WALK, made in code like `step_turn.gd`'s turns (MOVEMENT §11.6 step 10, 2026-12-25). For each figure: `sequences/<figure>/sneak.json`                  the walk, one stride that loops `sequences/<figure>/{sneak_start,sneak_stop,crouch_sneak}.json`   out of the idle, back into it, up from the crouch `poses/<figure>/hold_pistol_{sneak,low}.json`    both hands on a short weapon, its muzzle down: on the bent back of this walk (and of the run), and on the straight one One body for the armed walk and the empty-handed one: the hold is a pose of the arms laid over whatever he does, as the guards' carries are (`ActorCarryPose3D`), so it goes with the game's run and its walk too. The long guns have no stealth walk: they are put away first (Director, 2026-12-25). THE WALK is the bank's `caminhar_apressado_furtivamente`, one stride of it (the walk's rule: one stride is one GU, so every stop falls on the same foot): the bent back and the legs are the Director's choice (*"as costas curvadas e a cabeça fica encolhida entre os ombros"*). Its arms are not: they hold nothing, folded at the belly. Here the shoulders are raised, the neck stays down between them and the head looks ahead. The clip walks 7 degrees to its own right (`WAY`: turned back) and its planted feet slide 4 to 8 cm a step on the 1 m figure (the approved walk: 1); `_plant` pins whatever part of a foot is on the floor to the floor. It is in step with the game's walk (`LATER`), its left foot on the walk's own line, so the walk's three passages, the Director's, become its own (`_passage`). THE HOLD: HOW a hand holds the gun is read off the female's aim, for him too: his own is a half-open hand laid on the grip's side, which the aim hides and a lowered gun shows. WHERE the gun is (`HOLDS`) was searched for the straightest wrists (2026-12-25: the first try had the right one folded 120 degrees and the left one twisted 100 to 160): the forearms come down in a V along the barrel. An arm's turn is spread over shoulder, elbow and wrist (`SPREAD`), as the Director did by hand on the male's aim; `TripoPoseKit.solve_arm` leaves it all at the wrist. EMPTY HANDS: the arms of the game's own walk on the same feet, hung as gravity has them on the bent back, half the swing, the elbows more bent. Godot --headless --path . --script godot/scripts/tools/sneak_gait.gd [-- --figure male] [--dry] prints the checks and writes the files (one with `"hand": true` is the Director's and is never written over); `tripo_game_clips.gd` then takes them into the game set.

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `Seq` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `FPS` = `24.0`
- `IDLE_T` = `90.0 / 24.0`
- `SOURCE` = `"caminhar_apressado_furtivamente"`
- `FROM` = `44.0`
- `FRAMES` = `28`
- `CLOSE` = `10`
- `LATER` = `22`
- `WALK_STOP_AT` = `22`
- `WAY` = `7.0`
- `HEEL_BACK` = `0.02`
- `TOUCH` = `0.005`
- `STILL` = `0.008`
- `DROP` = `0.014`
- `CLEAR` = `0.012`
- `SIDES` = `["Right", "Left"]`
- `FINGERS` = `["Thumb", "Index", "Middle", "Ring", "Pinky"]`
- `TRUNK` = `["Spine", "Spine1", "Spine2"]`
- `ARM` = `["Shoulder", "Arm", "ForeArm", "Hand"]`
- `WALK` = `{"up": 12.0, "tuck": 8.0, "look": -2.0, "swing": 0.5, "bend": 40.0, "ahead": 9.0}`
- `PASSAGES` = `{"sneak_start": "walk_start", "sneak_stop": "walk_stop", "crouch_sneak": "crouch_walk"}`
- `HOLDS` = `{ "sneak": { "male": {"wrist": Vector3(-0.025, 0.045, 0.173), "pitch": -43.5, "yaw": 14.0, "cant": -9.0, "Right": -10.0, "Left": 23.0, "up": 15.0}, "female": {"wrist": Vector3(-0.025, 0.045, 0.169), "pitch": -43.5, "yaw": 14.0, "cant": -8.5, "Right": -10.0, "Left": 46.5, "up": 15.0}, }, "low": { "male": {"wrist": Vector3(-0.019, 0.045, 0.162), "pitch": -45.5, "yaw": 12.0, "cant": -4.0, "Right": -10.0, "Left": 60.0, "up": 4.0}, "female": {"wrist": Vector3(-0.017, 0.035, 0.171), "pitch": -46.5, "yaw": 14.5, "cant": -4.0, "Right": 30.5, "Left": 60.0, "up": 4.0}, }, }`
- `SPREAD` = `Vector2(0.30, 0.55)`

---

### `soft_sheet_sim_selftest.gd`

extends `SceneTree` · 329 lines

`godot/scripts/tools/soft_sheet_sim_selftest.gd`

> Selftest — SoftSheetSim (ROOF_MASTER_PLAN v0.28): the engine's port of the lab's Projective Dynamics sheet answers the two analytic gates the lab was validated on (a clamped strip against the EXACT DISCRETE beam, a hung chain against the catenary), is deterministic, never moves a pinned node, never sinks into the floor or a wall, and settles. The reference numbers come from `tools/research/cloth_lab/validate_pd.py`.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `soot_stamp_selftest.gd`

extends `SceneTree` · 218 lines

`godot/scripts/tools/soot_stamp_selftest.gd`

**Constants / tuning**
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`

---

### `soot_truth_selftest.gd`

extends `Node` · 104 lines

`godot/scripts/tools/soot_truth_selftest.gd`

> SOOT-TRUTH — `Room._soot_map` is the one truth and the soot plane is its projection (2026-10-02). `board_probe.py roundtrip --with-store` found 3-7 soot texels after a SaveState restore on PLAYGROUND: the live plane and the restored plane (which projects the map) disagreed. Three writers had each broken the rule; this pins each: 1. A cell no voxel stands on takes no soot: a blast commits its destruction BEFORE it stamps, so its ember CHARRED rows on the voxels it burnt away used to land in the map and outlive them. 2. Erasing a destroyed voxel's entry clears the PLANE in the same step (it only erased the map before, so the old tone stayed on screen and a restore, which projects the map, then differed). 3. A cell another claim still stands on keeps its scorch (the cell is the soot's key; it is not orphaned). 4. `settle_soot()` gives every cell a blast stamped the map's tone, including one no wave carried, and is idempotent.

**Constants / tuning**
- `RoomScript` = `preload("res://godot/scripts/world/room.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `stealth_core_selftest.gd`

extends `Node` · 449 lines

`godot/scripts/tools/stealth_core_selftest.gd`

> STEALTH-CORE selftest — the stealth loop AS IT BEHAVES TODAY, pinned before A2 builds on it (HERITAGE T5, 2026-11-11). Nothing here says the numbers are right: it says what they ARE, so a change to any of them is a decision someone makes, never a drift. The live path is `TurnController._apply_tic_result()` (Room's own copy only delegates to it), so its thresholds are the ones pinned: 0.25 / 0.50 / 0.75. 1. NoiseSystem: emit keeps the louder, decay is 0.25 a turn, a tile at or under 0 is gone. 2. TicSystem.evaluate_audio: Manhattan radius 2, distance factor 1 - d / 3, each wall x 0.6, silence is 0. 3. TicSystem.evaluate: raw chance = the guard's final probability x the state multiplier x the exposure multiplier. 4. TurnController._apply_tic_result: gain x 0.4 when seen, the per-state decay when not, the noise bonus, the three thresholds and the alert meter (gain 45 of 100, capped, the alarm at the cap). 5. GuardEnemy's FSM: escalation only, the timers, tick_state's de-escalation, hearing. 6. A guard who leans on a wall (2026-12-23): he looks where it has him facing, two tiles, half as sure; it is decided and held by the turn; an alarm leaves him facing the room, whole; a step or the end of it, as he was. 7. His eyes (2026-12-23): read off the head as it is posed, every layer on it included; the drawn beam starts at them and goes where they look in the same frame, ends on the walls and comes down to the floor with them. What he detects does not. Run: python3 tools/persistent/run_selftests.py --only stealth_core (a SCENE selftest: `TurnController` reads the `Telemetry` autoload, which only a scene run registers).

---

### `step_turn.gd`

extends `SceneTree` · 460 lines

`godot/scripts/tools/step_turn.gd`

> step_turn — a figure turning on the spot with one small step of each foot (MOVEMENT, 2026-12-22, rebuilt from the Director's ten photos). THE QUARTER, `turn_right` and `turn_left`: corners and square rounds. HALF A TURN at once, `half_turn_right` and `half_turn_left` (2026-12-23): turning back, on a round above all. 1.5 s each, one file per figure (`sequences/<fig>/<clip>.json`, the clip format of the Director's timelines). Every one starts and ends on the idle's frame 90 (the frame every pose layer is made on), turned by `turn_deg` about the ACTOR'S OWN middle, so whoever plays it takes the new facing at its end, nothing jumps, and any may follow any. What the photos show and this does: the weight is on one foot; the other, the one on the side of the turn, opens, turning at the hip and at the ankle about the vertical; the weight goes onto it; the first foot closes. The knees hardly bend, the planted foot does not turn. The rig's idle stands closer than a man does (its ankles are 6 cm of the 1 m figure apart), so a foot opened straight onto its new place would land on the other shoe (a quarter of its sole): it lands `OPEN_AT`, clear of it, and comes in as it lets the weight go again, up onto its toes the way the idle holds it. To the LEFT the free foot is on the far side of the turn: it takes that open place first, and the weight, and the left foot opens. THE HALF TURN is the same two steps meant (Director, 2026-12-23: *"com um pouco mais de abertura nos pés, fazendo o giro pra trás com mais intenção"*): the right foot opens wider and behind the other heel (`HALF_OPEN_AT`), so far that the planted foot turns with him, on its ball, as its heel comes up; the head is well ahead of the body, the trunk bows a little into the step, the arms swing out after it. A foot is one place of its ball on the floor, a turn and a raised heel; the legs are solved from the hips to the ankles (`TripoPoseKit.solve_leg`), the knee looking between the foot and the hips; the hips ride as high as the straighter leg lets them. The head leads, then the chest, then the hips; the arms are the idle's and hang back a little. Godot --headless --path . --script godot/scripts/tools/step_turn.gd                        writes the files and prints the checks Godot --path . --script godot/scripts/tools/step_turn.gd -- --sheet <png> [--dry] [--figure male] [--clip half_turn_right]

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `Mesh3D` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `THUG_BODIES` = `{"male": "_pool_biker_male", "female": "_pool_biker_female"}`
- `IDLE_T` = `90.0 / 24.0`
- `FPS` = `24.0`
- `FILE` = `"res://ASSETS/ANIMATIONS/sequences/%s/%s.json"`
- `OPEN_AT` = `{"male": Vector3(0.010, -0.082, -90.0), "female": Vector3(0.010, -0.090, -90.0)}`
- `HALF_OPEN_AT` = `{"male": Vector3(0.016, -0.084, -146.0), "female": Vector3(0.012, -0.090, -146.0)}`
- `OVER_LEFT` = `0.012`
- `OVER_OPEN` = `0.022`
- `KNEE_WITH_FOOT` = `0.7`
- `HEIGHT_FRAMES` = `3`
- `CLIPS` = `{ "turn_right": { "deg": -90.0, "length": 1.5, "open": OPEN_AT, "seen": "start", "lag": 0.05, "head": [0.00, 1.04], "chest": [0.05, 1.22], "hips": [0.10, 1.36], "weight": [[0.0, "start"], [0.28, "left"], [0.80, "open"], [0.94, "open"], [1.44, "end"]], "steps": [ {"foot": "Right", "spot": "open", "from": 0.06, "to": 0.52, "lift": 0.010, "around": 0.016}, {"foot": "Left", "spot": "end", "from": 0.74, "to": 1.14, "lift": 0.008, "heel": 8.0, "peel": 0.20}, {"foot": "Right", "spot": "end", "from": 1.14, "to": 1.50, "lift": 0.004}, ], "lean": [[0.0, 0.0], [0.32, -1.6], [0.62, 0.0], [0.96, 1.6], [1.30, 0.0], [1.5, 0.0]], }, "turn_left": { "deg": 90.0, "length": 1.5, "open": OPEN_AT, "seen": "end", "lag": 0.05, "head": [0.00, 1.08], "chest": [0.12, 1.28], "hips": [0.22, 1.44], "weight": [[0.0, "start"], [0.08, "start"], [0.50, "open"], [0.74, "open"], [1.20, "left"], [1.48, "end"]], "steps": [ {"foot": "Right", "spot": "open", "from": 0.00, "to": 0.34, "lift": 0.005}, {"foot": "Left", "spot": "end", "from": 0.52, "to": 0.92, "lift": 0.010, "heel": 8.0, "peel": 0.18}, {"foot": "Right", "spot": "end", "from": 1.08, "to": 1.50, "lift": 0.008, "heel": 8.0, "peel": 0.16, "around": -0.016}, ], "lean": [[0.0, 0.0], [0.24, -0.6], [0.60, 1.6], [0.94, 0.0], [1.22, -1.6], [1.5, 0.0]], }, "half_turn_right": { "deg": -180.0, "length": 1.5, "open": HALF_OPEN_AT, "seen": "start", "lag": 0.07, "head": [[0.0, 0.0], [0.22, 0.33], [0.48, 0.71], [0.84, 1.0]], "chest": [[0.04, 0.0], [0.24, 0.20], [0.50, 0.55], [0.98, 1.0]], "hips": [[0.0, 0.0], [0.07, 0.01], [0.42, 0.40], [0.60, 0.57], [1.02, 0.96], [1.20, 1.0]], "weight": [[0.0, "start"], [0.20, "left"], [0.62, "open"], [0.74, "open"], [1.28, "end"]], "steps": [ {"foot": "Right", "spot": "open", "from": 0.06, "to": 0.46, "lift": 0.018, "around": 0.020}, {"foot": "Left", "spot": "end", "from": 0.60, "to": 1.02, "lift": 0.016, "heel": 6.0, "peel": 0.48, "pivot": -52.0}, {"foot": "Right", "spot": "end", "from": 1.02, "to": 1.48, "lift": 0.012, "heel": 12.0, "peel": 0.16}, ], "lean": [[0.0, 0.0], [0.26, -2.2], [0.52, 0.0], [0.84, 2.2], [1.18, 0.0], [1.5, 0.0]], "bow": [[0.0, 0.0], [0.34, 5.0], [0.80, 3.0], [1.24, 0.0]], }, "half_turn_left": { "deg": 180.0, "length": 1.5, "open": HALF_OPEN_AT, "seen": "end", "lag": 0.07, "head": [[0.0, 0.0], [0.28, 0.33], [0.60, 0.72], [0.98, 1.0]], "chest": [[0.04, 0.0], [0.32, 0.20], [0.64, 0.56], [1.12, 1.0]], "hips": [[0.0, 0.0], [0.10, 0.01], [0.40, 0.20], [0.60, 0.42], [0.96, 0.82], [1.18, 0.97], [1.32, 1.0]], "weight": [[0.0, "start"], [0.04, "start"], [0.46, "open"], [0.62, "open"], [1.10, "left"], [1.46, "end"]], "steps": [ {"foot": "Right", "spot": "open", "from": 0.00, "to": 0.40, "lift": 0.014}, {"foot": "Left", "spot": "end", "from": 0.50, "to": 0.94, "lift": 0.018, "heel": 10.0, "peel": 0.16}, {"foot": "Right", "spot": "end", "from": 1.02, "to": 1.50, "lift": 0.014, "heel": 6.0, "peel": 0.50, "pivot": 58.0, "around": -0.020}, ], "lean": [[0.0, 0.0], [0.24, -0.8], [0.60, 2.2], [0.94, 0.0], [1.20, -2.0], [1.5, 0.0]], "bow": [[0.0, 0.0], [0.40, 5.0], [0.86, 3.0], [1.30, 0.0]], }, }`
- `CHEST_SHARE` = `{"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}`
- `HEAD_SHARE` = `{"Neck": 0.45, "Head": 0.55}`

---

### `strike_selftest.gd`

extends `Node` · 44 lines

`godot/scripts/tools/strike_selftest.gd`

> The strike's rules (ENEMIES §12.16, Director 2026-12-23): whom the agent is undetected by, and what a blow comes to.

**Constants / tuning**
- `Shots` = `preload("res://godot/scripts/world/controllers/agent_shot_controller.gd")`

---

### `structural_support_selftest.gd`

extends `SceneTree` · 152 lines

`godot/scripts/tools/structural_support_selftest.gd`

> Selftest — StructuralSupport (ROOF_MASTER_PLAN R-D12, G1): what has no support is found, what is held is not. Synthetic fixtures answer the RULE (a post, a stump, a bridge, a hanging chain, the order of a cascade); the REAL case (the post the blast on ROOF_LAB leaves) is the `roof_post` take's `[STRUCT]` line.

**Constants / tuning**
- `GROUND` = `80`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `surface_rules_selftest.gd`

extends `SceneTree` · 48 lines

`godot/scripts/tools/surface_rules_selftest.gd`

> R3D-SURFACES tags — the closed vocabulary, the material tags and the patch rules (`res://surfaces/rules.json`), against the real material files and the art on disk: every tag a material declares is in the vocabulary, every patch kind that has art has a rule, and the rule says what the catalog says (no leaf in the desert, a leaf on grass, nothing for a kind with no rule).

**Constants / tuning**
- `SurfaceRulesClass` = `preload("res://godot/scripts/systems/surface_rules.gd")`
- `MaterialRegistryClass` = `preload("res://godot/scripts/systems/material_registry.gd")`

---

### `telemetry_selftest.gd`

extends `Node` · 173 lines

`godot/scripts/tools/telemetry_selftest.gd`

> TEL-01 Test: the Telemetry timeline. ⚠️ RUNS AS A SCENE, not as a `--script` SceneTree — `Telemetry`, `DevFlags` and `VersionInfo` are autoloads, which exist as globals only when a MAIN SCENE runs (see `dev_flags_selftest` for the same warning). `run_selftests.py` launches `telemetry_selftest.tscn` that way. ⚠️ `SceneTree.quit(code)` is DEFERRED, so every failing branch also returns. WHAT THIS PINS, and why each one is here rather than assumed: 1. Disarmed by default. A build without `TELEMETRY=1` must write nothing — otherwise every measurement ever taken without the flag carries its cost. 2. The logcat line's exact shape. `bench_analyze.py` (TEL-07) splits on spaces, so a value with a space in it, or a vector printed as `(3, 4)`, silently shifts every field after it. 3. The file sink round-trips: the session header comes first, `seq` has no gaps, the clock never runs backwards, and a vector arrives as an array. A gap in `seq` is how the analyzer counts DROPPED lines, so a sink that skips numbers on its own would report losses that never happened. 4. A channel filter drops what it should and never drops `session`. 5. Counters belong to one window: taking them resets them.

---

### `texture_resolver_selftest.gd`

extends `SceneTree` · 390 lines

`godot/scripts/tools/texture_resolver_selftest.gd`

> TextureResolver — Selftest (TEX-CATALOG-01) Validates all resolver tiers, validations, and fallback chain Usage: godot --headless --script res://godot/scripts/tools/texture_resolver_selftest.gd Output: "TEX-CATALOG-01 SELFTEST: PASS" + exit 0, or "...FAIL" + exit 1

**Constants / tuning**
- `TextureResolverClass` = `preload("res://godot/scripts/systems/texture_resolver.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`
- `TEST_USER_DIR` = `"user://textures_test/"`
- `TEST_DEFAULT_DIR` = `"user://textures_defaults_test/"`

---

### `tie_scene_selftest.gd`

extends `SceneTree` · 152 lines

`godot/scripts/tools/tie_scene_selftest.gd`

> TieScene selftest, on the game sets themselves: every way a guard is knocked out now, on each kind of body, tied by both Agents (MOVEMENT §4.2). The scene begins and ends on the poses the game has around it, no planted foot slides, nothing jumps, his limbs stay off the floor and end together, and the Agent's hands are on what he moves. `DETAIL=1` in the environment prints a line per case.

**Constants / tuning**
- `Tie` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `FALLS` = `["choke_guard", "choke_guard_side", "choke_guard_side_r", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6", "club_ko_front", "club_ko_front_2", "club_ko_front_3"]`
- `BODIES` = `[["male", 1.0], ["male", 1.1], ["female", 1.0]]`
- `CM` = `196.0`
- `MET` = `2.5`
- `SLIDE` = `0.6`
- `JUMP` = `20.0`
- `REACH` = `19.0`
- `FLOOR` = `-1.0`
- `APART` = `16.0`

---

### `tripo_figure_selftest.gd`

extends `SceneTree` · 554 lines

`godot/scripts/tools/tripo_figure_selftest.gd`

> tripo_figure_selftest — MOVEMENT MV-4, first slice: what a Tripo actor reads before it is drawn. The drawing is checked by capture; this pins what a capture cannot see: that each figure's GAME SET exists, holds the clips the game plays and is the bank decoded today (a stale set would play yesterday's clip with no error), that every clip is IN PLACE (the grid moves the actor, a drifting Hips would walk it off its cell) with the Hips at the figure's own height, that the travel the walk is phased by is there, and that the rig answers the bones and pieces the game asks it for. Since 2026-11-08 also the POSES (`TripoFigure.POSES`, `pose_<id>` in the game set): present, the bank-and-solver output of today, the wrists where the spec puts them, and the aim layer (`ActorAimPose3D`) neutral at weight 0 and exactly the pose at the stops.

**Constants / tuning**
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `AimPoseRef` = `preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `AimSequenceRef` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `PackDrawRef` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `KneelDrawRef` = `preload("res://godot/scripts/geometry/kneel_draw.gd")`
- `BowlThrowRef` = `preload("res://godot/scripts/geometry/bowl_throw.gd")`
- `GrenadeDrawRef` = `preload("res://godot/scripts/geometry/grenade_draw.gd")`
- `LEG_MAX_M` = `0.03`
- `DRIFT_MAX_M` = `0.001`
- `MATCH_MAX_M` = `0.0001`
- `STEP_AT` = `0.7`

---

### `tripo_game_clips.gd`

extends `SceneTree` · 49 lines

`godot/scripts/tools/tripo_game_clips.gd`

> tripo_game_clips — writes the game's clip set of each Tripo Agent (MOVEMENT MV-4, first slice, 2026-11-05). The bank (`ASSETS/ANIMATIONS/bank/`) stays out of the APK; the clips the game plays (`TripoFigure.GAME_CLIPS`) are decoded for each figure's own skeleton (`TripoFigure.bank_clip()`: the Hips in its metres, in place, the travel as `travel_m`) and saved as one `AnimationLibrary` per figure at `TripoFigure.GAME_LIBRARY`, which the APK carries. Re-run it whenever the bank or a figure changes. Usage (from the repo root): /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script godot/scripts/tools/tripo_game_clips.gd

**Constants / tuning**
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`

---

### `tripo_pose_dump.gd`

extends `SceneTree` · 115 lines

`godot/scripts/tools/tripo_pose_dump.gd`

> tripo_pose_dump — what a Blender pose session starts from (MOVEMENT, 2026-11-08; `tools/persistent/pose_lab.py` runs it). For one figure it writes into a folder: <figure>_rest.json            every bone of the LIGHT rig: name (Mixamo, no prefix), parent, the REST rotation / origin in skeleton space, as Godot reads them. Blender needs it to turn a Godot local rotation into a pose bone and back without guessing the importer's bone frames. <figure>_idle.json            every bone's LOCAL rotation in the idle clip at t = 0, or at the `--idle-frame=N` asked (24 fps clip frames; MOVEMENT 2026-11-12: frame 145 is the one whose coat lies farthest from the legs, female and male) (the pose a layer sits on): Blender shows the bones a pose does not name as the game has them. <figure>_<id>_start.json      the pose `id` as the game plays it TODAY (the Director's file when there is one, else the solved pose): `TripoFigure.pose_to_json()`. Usage (from the repo root): /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script godot/scripts/tools/tripo_pose_dump.gd -- <figure> <out_dir> [<pose id> ...] With no pose id, every pose of `TripoFigure.POSES` is written. `--idle-frame=N` may stand anywhere after the out_dir.

**Constants / tuning**
- `TripoFigureRef` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`

---

### `turn_stance_selftest.gd`

extends `SceneTree` · 142 lines

`godot/scripts/tools/turn_stance_selftest.gd`

> ActorTurnStance3D selftest, on the game set itself: whatever he holds up (a grenade ready, a gun at the hip or at the eye), a turn on the spot starts as that stance and ends as it turned about his own middle, a planted foot stays where it is, nothing jumps and the hips stay up; and an aim off the way he faces turns the hands by just that much, on feet that do not move.

**Constants / tuning**
- `Turn` = `preload("res://godot/scripts/geometry/actor_turn_stance3d.gd")`
- `Layer` = `preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")`
- `Seq` = `preload("res://godot/scripts/geometry/aim_sequence.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `HELD` = `[ ["throw_overhand", "cocked", ["turn_right", "turn_left", "half_turn_left"]], ["draw_pistol", "", ["turn_right", "turn_left", "half_turn_right"]], ["draw_shotgun", "hip", ["turn_right", "turn_left", "half_turn_right"]], ["draw_shotgun", "", ["turn_left"]], ]`
- `DT` = `1.5 / 60.0`
- `MET` = `0.0005`
- `STILL` = `0.0008`
- `JUMP` = `0.060`
- `SINK` = `0.015`

---

### `vent_emitter_selftest.gd`

extends `SceneTree` · 65 lines

`godot/scripts/tools/vent_emitter_selftest.gd`

> R3D-SURFACES SM-6 — `VentEmitter`: the timing is pure and deterministic, vents are out of phase, a hitch does not burst, a bad kind is refused, and the `ground_vents` section reaches the compiler on the real gallery map.

**Constants / tuning**
- `VentEmitterClass` = `preload("res://godot/scripts/overlays/vent_emitter.gd")`
- `FileMapSourceClass` = `preload("res://godot/scripts/world/maps/file_map_source.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`

---

### `version_info_selftest.gd`

extends `Node` · 74 lines

`godot/scripts/tools/version_info_selftest.gd`

> VERSION-01 Test: VersionInfo singleton initialization TEST-DEBT-03 (2026-09-01) — RUNS AS A SCENE, not as a `--script` SceneTree. `VersionInfo` is an autoload, and Godot registers autoload names as parse-time globals (and adds their nodes) only when a MAIN SCENE runs. Under `--script` this file did not merely fail its assertions, it failed to LOAD: "Compile Error: Identifier not found: VersionInfo" — so the one test of the version singleton had never run since the day it was written. Launched as `res://godot/scripts/tools/version_info_selftest.tscn` the autoload is real; run_selftests.py knows to invoke a `*_selftest.tscn` that way.

---

### `vox_model_selftest.gd`

extends `SceneTree` · 160 lines

`godot/scripts/tools/vox_model_selftest.gd`

> Selftest — VoxModel (the `.vox` parser) and VoxPropBuilder (scale, material, hollow, centre). Pure: bytes built in memory.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

---

### `voxel_decal_selftest.gd`

extends `SceneTree` · 247 lines

`godot/scripts/tools/voxel_decal_selftest.gd`

> DESTRUCTION_MASTER_PLAN D32 — damage-decal ART selftest. Rodar: godot --headless --script res://godot/scripts/tools/voxel_decal_selftest.gd What this suite exists to catch: a decal family, a variant or a generic mark missing from disk, or the generator's manifest drifting from the constants the board reads. Nothing fails loudly otherwise — a mark is silently dropped. R3D-END END-4: the criteria about WHICH NAME a (tier, cause, side) resolves to went with the 2D name resolver (`damage_variant_material()` and its plan parsers); the board picks a decal by (family, material, variant) and this suite keeps the asset side of that. Deliberately NOT asserted here: what the decal looks like. That is verified on the asset side (the generator's own geometry checks) and by real capture.

**Constants / tuning**
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `MANIFEST_PATH` = `"res://ASSETS/materials/manifest.json"`
- `DECAL_NAME_TEMPLATE` = `"res://ASSETS/materials/%s/decals/decal_%s_%s_%d.png"`
- `GENERIC_MARK_TEMPLATE` = `"res://ASSETS/materials/_generic/decals/decal_generic_%s_%d.png"`
- `GENERIC_MARK_VARIANT_COUNT` = `3`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_every_family_variant_has_an_asset() -> void:`
- `func test_manifest_agrees_with_the_renderer() -> void:`
- `func test_every_data_reachable_tier_has_art() -> void:`

---

### `voxel_fire_selftest.gd`

extends `SceneTree` · 66 lines

`godot/scripts/tools/voxel_fire_selftest.gd`

> M6 (Director 2026-10-19) — the fire lava starts on voxels: it catches, spreads only to what is flammable enough, burns `burn_turns`, then eats or chars the voxel by its `burn_consumption`; it never lights a voxel twice and is capped. Pure state over lookup callables, plus the real material rows.

**Constants / tuning**
- `FireClass` = `preload("res://godot/scripts/systems/voxel_fire.gd")`

---

### `voxel_handle_selftest.gd`

extends `SceneTree` · 249 lines

`godot/scripts/tools/voxel_handle_selftest.gd`

> R3D-CLAIMS C1 Test: a claim reached WITHOUT its persistent object. `VoxelStore.voxel_of(claim)` builds a transient `Voxel` from the store's own arrays. R3D-CLAIMS removes the ~296 000 persistent wrappers (~990 B each on the Moto), so everything that today holds one has to be able to ask for it again, and the new one has to be INTERCHANGEABLE with the old: same cell, level, container, state, and the same dirty bit. What this pins, against the persistent objects of a real fixture (a banded slice, a slice sharing a corner cell, slabs, a junction column): 1. EVERY claim: `voxel_of()` answers the persistent voxel's grid_pos, level, claim, container id and state, and `container_of()` is the container that holds it. 2. A write through a HANDLE is the persistent voxel's: damage, visibility, and the dirty bit (the container's `dirty_count` moves once), and a clear through the PERSISTENT voxel clears the handle's. 3. Two handles of one claim share their dirty bit (it used to be per wrapper: that was the bug-in-waiting). 4. A claimless voxel (a detached fixture) keeps its own dirty flag and never touches the store's bits. 5. Mutation control: the check of (1) FAILS when a handle is built for the wrong claim. 6. RELEASED containers (`VoxelStore.build(..., release_objects = true)`, C2): the persistent objects are gone, `voxel_at(i)` makes ONE handle per claim and keeps it, `voxels` converts the container back to full objects that REUSE the handles already made and match the cells the fixture was built with, `Stats` counts the conversion, and `clear_all_dirty()` clears the store's bits without making a handle. 7. CELLS (C4): the generators fill `add_cell()` and make NO object; the store reads the cells; reading `voxels` before the store turns the container into objects and `Stats.from_cells` counts it; after a store has bound it the objects carry `claim = offset + i`; a released container keeps its cells, so a SECOND store built over it answers the same cells.

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_every_claim_matches(store: VoxelStore) -> void:`
- `func test_write_through_handle(store: VoxelStore) -> void:`
- `func test_handles_share_dirty(store: VoxelStore) -> void:`
- `func test_claimless_voxel_keeps_its_own_flag(store: VoxelStore) -> void:`
- `func test_mutation_control(store: VoxelStore) -> void:`
- `func test_released_containers() -> void:`
- `func test_cells_mode() -> void:`

---

### `voxel_light_incremental_selftest.gd`

extends `SceneTree` · 195 lines

`godot/scripts/tools/voxel_light_incremental_selftest.gd`

> VL-03 selftest — incremental repaint must match a full rebuild exactly. Run: godot --headless --script res://godot/scripts/tools/voxel_light_incremental_selftest.gd A temporal light (flicker/pulse) toggles energy_multiplier on the SAME LightSource instance and repaints only VoxelLightField.gus_in_light_range() via clear_caches() + bucket_for() — never a full build(). The whole point of VL-03 is that this must be indistinguishable from re-deriving everything from scratch: 1. Every voxel INSIDE the toggled light's influence set must read the same bucket as a fresh build() with the light at its new energy would give. 2. Every voxel OUTSIDE that influence set must be UNCHANGED by the toggle (clear_caches() must not corrupt values a caller reads for cells the incremental pass never touched). 3. The static factor (surface/soot/under-structure) must survive the toggle unchanged — it does not depend on which lights are on.

**Constants / tuning**
- `VLF` = `preload("res://godot/scripts/systems/lighting/voxel_light_field.gd")`
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_influence_set_matches_full_rebuild() -> void:`
- `func test_cells_outside_influence_set_unchanged() -> void:`
- `func test_static_factor_survives_toggle() -> void:`

---

### `voxel_persist_selftest.gd`

extends `SceneTree` · 97 lines

`godot/scripts/tools/voxel_persist_selftest.gd`

> VL-PERSIST selftest — the coordinate math destruction persistence relies on. Run: python3 tools/persistent/run_selftests.py --only voxel_persist Destruction is recorded in BASE (N-frame) voxel coords and re-applied per view by PerspectiveMapper.cell_to_base / cell_from_base at 8× the GU resolution (base_size × VOXELS_PER_UNIT_AXIS). Two properties must hold or holes land on the wrong voxels after a rotation: 1. cell_from_base and cell_to_base are exact inverses at voxel scale. 2. A voxel's rotation is consistent with its owning GU's rotation — the 8×8 quadrant rotates coherently, so a voxel stays inside its rotated GU. (Property 3, the panel rotating with `layout_with_perspective()`, went 2026-11-11 with that function, HERITAGE T1: the game stopped rotating a layout at R3D-ROT.)

**Constants / tuning**
- `PM` = `preload("res://godot/scripts/world/utilities/perspective_mapper.gd")`
- `GeometryCoordsClass` = `preload("res://godot/scripts/geometry/geometry_coords.gd")`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_voxel_roundtrip_all_directions() -> void:`
- `func test_voxel_stays_in_rotated_gu() -> void:`

---

### `voxel_store_selftest.gd`

extends `SceneTree` · 428 lines

`godot/scripts/tools/voxel_store_selftest.gd`

> RENDER3D R3D-1b Test: the shadow `VoxelStore` holds what the objects hold. WHAT THIS PINS, each against `BoardProbe`'s own dump of the OBJECTS, so a check reads "the store says what the objects say" rather than "the store says what this test expects": 1. A built store dumps identically to the objects — a banded slice, slabs, a junction column, a cell two slices claim, and a slab whose voxels are out of box order (which must be found irregular and served by a table, not by the arithmetic). 2. A damage write through `Voxel.set_damage()` lands in the store: dumps identical, and the derived grid follows (destroyed → not occupied). 3. A cell two claims hold: destroying the first hands ownership to the second while the cell stays occupied; destroying both empties it. Grid rebuilt from the claims agrees at each step. 4. A write into the out-of-order slab lands on the right claim. 5. A write the store cannot place is COUNTED: a voxel of a container the store never saw. A container-less projection (`WorldDelta.project_voxel()`) is not a claim and is not counted. 7. The glass pane queries (R3D-14): `glass_pane_face_at()` answers from the claims what the hidden glass layer used to. A banded glass slice is a pane only on its glass levels, on the slice's face; a glass INTERIOR slab is a pane (face NW), a glass CEILING slab is a horizontal pane (`PANE_HORIZONTAL`, ROOF R-D5; it was not one before 2026-10-11); a cell two glass claims hold answers for the LAST visible one, and for the other once that one is destroyed; a destroyed pane and a cell with no glass answer 0. 6. `occupancy_dict_after()`, the cook's predicted occupancy, works per CLAIM: a cell two claims hold stays occupied while one of them is gone and empties when both are, a cell one claim holds empties with it, and the store itself is not written (R3D-13: the per-cell predecessor emptied a box corner at the first claim destroyed, which put the cook's light 21 and 13 cells from a full relight on PLAYGROUND).

**Constants / tuning**
- `BoardProbeClass` = `preload("res://godot/scripts/systems/board_probe.gd")`
- `OUT_DIR` = `"user://voxel_store_selftest"`

**Public vars**
- `var passed: int = 0`
- `var failed: int = 0`

**Public API**
- `func test_build_matches_objects(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_write_mirrors(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_collision_ownership(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_irregular_write(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_unplaceable_writes_counted(store: VoxelStore) -> void:`
- `func test_occupancy_after(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_occupancy_live(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_gone_claims(fixture: Dictionary, store: VoxelStore) -> void:`
- `func test_glass_panes(fixture: Dictionary, store: VoxelStore) -> void:`

---

### `wall_pose.gd`

extends `SceneTree` · 487 lines

`godot/scripts/tools/wall_pose.gd`

> wall_pose — the poses against a wall (ENEMIES / MOVEMENT, 2026-12-21; rebuilt 2026-12-22 on the Director's words): a guard leaning on it. The wall is on an edge of the GU the actor stands in, and he stands in the MIDDLE of it: *"as pernas vão fazer um pequeno ângulo, mais ou menos do meio da GU até a parede"*. So the wall is where it is (`ActorMesh3D.WALL_FACE_GU` from the actor's middle, in the figure's own metres for its size: `TripoFigure.WALL_SIZES`), the feet stay where the idle has them, and the body goes to the wall. THE BACK poses (`"wall": "back"`): the seat AND the shoulder blades on it, alone or with someone in front. THE SIDE poses (`"wall": "side"`): a shoulder on it and the body turned along it, to the neighbour in the next GU: two people talking. Director's references (2026-12-21): back with arms crossed and one foot flat on the wall; back with arms crossed and the legs crossed; one shoulder on it, hands in the pockets, legs crossed. Everything starts from the IDLE's frame 90 (the frame every pose layer is made on). The hips are turned as the row says, the trunk bends until the SKIN of the clothed body (`BodySkin`, the one body all the thugs of the figure wear) touches the wall at both places, the hips go down as far as the leg that bears lets them, the legs are solved to the feet (`TripoPoseKit.solve_leg`) and the arms to where the wrists go (`TripoPoseKit.solve_arm`). The left leg bears, as in the idle; the right one, free, stays, crosses in front or puts its sole on the wall. Written as pose files (`poses/<fig>/wall_<id>.json`) unless `--dry`, the meta `wall` with them: {axis, distance, side, size, seat}, `seat` the point of the Hips that is on the wall (their own frame): `TripoWallLean` makes the way there. A file with `"hand": true` is the Director's and is never written over. Godot --headless --path . --script godot/scripts/tools/wall_pose.gd                      writes the files and prints what touches the wall Godot --path . --script godot/scripts/tools/wall_pose.gd -- --sheet <png> [--dry] [--figure male] [--only back_foot] draws each pose from the game's four views and a fifth, the PROFILE with the wall's plane drawn (is the back on it?)

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `Mesh3D` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `IDLE_T` = `90.0 / 24.0`
- `THUG_BODIES` = `{"male": "_pool_biker_male", "female": "_pool_biker_female"}`
- `POSES` = `{ "back": {"wall": "back", "hips": Vector3(6.0, 6.0, 0.0), "leg": 0.985, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "crossed", "look": Vector2(18.0, 0.0)}, "back_foot": {"wall": "back", "hips": Vector3(5.0, 0.0, 0.0), "leg": 0.998, "free": "sole", "foot": Vector2(-0.01, 0.24), "turn": -24.0, "arms": "crossed", "look": Vector2(16.0, 0.0)}, "back_pockets": {"wall": "back", "hips": Vector3(7.0, 0.0, 0.0), "leg": 0.996, "free": "stand", "arms": "pockets", "look": Vector2(20.0, 0.0)}, "side": {"wall": "side", "hips": Vector3(2.0, 0.0, 0.0), "leg": 0.997, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "pockets", "look": Vector2(12.0, 0.0)}, ## For whoever carries a long gun (Director, 2026-12-21): the same stance, the arms left to the carry layer. "back_armed": {"wall": "back", "hips": Vector3(6.0, 6.0, 0.0), "leg": 0.985, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "none", "look": Vector2(18.0, 0.0)}, "back_foot_armed": {"wall": "back", "hips": Vector3(5.0, 0.0, 0.0), "leg": 0.998, "free": "sole", "foot": Vector2(-0.01, 0.24), "turn": -24.0, "arms": "none", "look": Vector2(16.0, 0.0)}, "side_armed": {"wall": "side", "hips": Vector3(2.0, 0.0, 0.0), "leg": 0.997, "free": "cross", "foot": Vector2(0.060, 0.062), "turn": 38.0, "heel": 34.0, "arms": "none", "look": Vector2(12.0, 0.0)}, }`
- `SOLE_TO_ANKLE` = `0.068`
- `CARRIED` = `"carry_shotgun_sawed_off_two_low"`
- `SPINE_SHARE` = `{"Spine": 0.3, "Spine1": 0.35, "Spine2": 0.35}`
- `SIDE_FOLLOWS` = `Vector2(0.75, 0.6)`
- `HIPS_ROUNDS` = `10`
- `BEND_ROUNDS` = `24`

---

### `wall_visit_selftest.gd`

extends `SceneTree` · 237 lines

`godot/scripts/tools/wall_visit_selftest.gd`

> WallVisit selftest: the order of a guard's visit to the wall and its yaw, how he leaves it when told to, at any moment, and, on the game set itself, that the clips it chains hold together: the turns are exact quarters and halves about the actor's middle, a foot always stands still, the feet do not move while the hips go to the wall, the wall is where the board has it for every body, and nothing jumps from one passage to the next (`TripoFigure` turn_*, half_turn_*, lean_*, wall_*). That the skin ends ON the wall is `wall_pose.gd`'s own check, when it solves a pose.

**Constants / tuning**
- `Visit` = `preload("res://godot/scripts/geometry/wall_visit.gd")`
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `Kit` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `Mesh3D` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `DT` = `1.0 / 60.0`
- `SECONDS` = `{"turn_right": 1.5, "turn_left": 1.5, "half_turn_right": 1.5, "lean_x": 1.8, "wall_x": 4.0}`
- `STAYS` = `8.0`
- `STILL` = `0.0008`
- `JUMP` = `0.030`

---

### `weapon_low_selftest.gd`

extends `Node` · 318 lines

`godot/scripts/tools/weapon_low_selftest.gd`

> A short weapon goes with the Agent low in both hands, and in a fight a long one at his hip; out of a fight that one is put away first; and his dress says how he walks (Director, 2026-12-25). On the game's own path: `Agent.move_along_path` over the real figure, both of them, on a stand-in board. What is held to: he sets off only once the gun is where it travels (or put away); on the walk and on the run its muzzle keeps to the floor ahead, a long gun's to the way he goes, and his arms do not swing; nothing jumps; it stays there after the stop; raised again it is the stance it was, and put away it is gone. In black it comes from under the pack on his back, in his uniform out of the coat.

**Constants / tuning**
- `Fig` = `preload("res://godot/scripts/geometry/tripo_figure.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `PACE` = `4.0`
- `DOWN` = `Vector2(25.0, 75.0)`
- `LEVEL` = `Vector2(-10.0, 15.0)`
- `LEANT` = `Vector2(10.0, 50.0)`
- `STILL` = `3.0`
- `ASIDE` = `30.0`
- `REACH` = `0.03`
- `FASTEST` = `6.0`
- `SAME` = `0.002`

---

## ui/

### `controls_panel.gd`

`class_name ControlsPanel` · extends `WindowBase` · 122 lines

`godot/scripts/ui/controls_panel.gd`

> PAUSE-MENU-02: Controls Panel.

**Public API**
- `func open() -> void:`

---

### `detonate_context_menu.gd`

`class_name DetonateContextMenu` · extends `Control` · 185 lines

`godot/scripts/ui/detonate_context_menu.gd`

> DetonateContextMenu — small black-box context menu for right-clicking an interactive TEST-ZONE prop (placeholder, 2026-07-21). One parameterised action then a separator then "Cancelar (Esc)". Enter/Space activate the focused button natively (Godot's own Control focus system) — no custom accept handling needed. Esc and outside-clicks are handled by the caller (room.gd owns all mouse/keyboard coordination — see its _unhandled_input), not here, so there is exactly one place deciding "is the menu open" instead of two competing input handlers. WEAPON-FIRE-01 (2026-07-29): the action label and its handler are now passed in at open_at() time, because a second prop type needed a second verb ("Atirar" on a bench weapon vs. "Detonar" on a grenade). One shared menu INSTANCE is deliberate, not incidental: room.gd's _unhandled_input treats any click while `_context_menu.visible` as an outside-click cancel, and a second instance would need that guard to know about both. MOVEMENT §11.6 step 3 (2026-11-22): an optional SECOND action under the first, for a long gun's two shots (from the hip / aimed). Hidden unless open_at() names it; Enter still fires the first. 2026-12-28: a LIST of actions of any length (`open_rows`), for what the Agent can do where he is (`AgentMenuController`); `open_at`'s one or two are a list too. Whoever opens it over another's closes that one first, so each knows by `closed` that the box is no longer its own. The class and file name are now historical — this is no longer detonation specific. Renaming both is a follow-up, not a silent partial rename that would leave the file and the class disagreeing.

**Signals**
- `signal cancelled`
- `signal opened`
- `signal closed`

**Constants / tuning**
- `EDGE_PX` = `8.0`
- `ASIDE` = `0.45`
- `ONE_COLUMN_MOST` = `3`

**Public API**
- `func open_rows(rows: Array) -> void:`
- `func place(top: Vector2, gap_px: float, under: Vector2 = Vector2.INF, within: Rect2 = Rect2()) -> void:`
- `func open_at(top_anchor_screen_pos: Vector2, gap_above_px: float = 30.0, action_key: String = "ui.context_menu.detonate", on_confirm: Callable = Callable(), second_key: String = "", on_second: Callable = Callable()) -> void:`
- `func row_rect(id: String) -> Rect2:`
- `func row_ids() -> Array:`
- `func close() -> void:`

---

### `enemy_banner_panel.gd`

`class_name EnemyBannerPanel` · extends `"res://godot/scripts/ui/window_base.gd"` · 31 lines

`godot/scripts/ui/enemy_banner_panel.gd`

**Public vars**
- `var lbl_enemy_turn: Label`

**Public API**
- `func show_banner() -> void:`
- `func hide_banner() -> void:`

---

### `event_card.gd`

extends `Control` · 376 lines

`godot/scripts/ui/event_card.gd`

> AN EVENT CARD (`INTERFACE` Part 8; Director, 2026-12-25): it comes out of what it is about to the middle of the screen, the board goes dark round it while the engine makes the change, it says what is happening over a slow picture, and leaves upward. The Agent's change of dress is the first; new weapons, items and rewards are to use the same card. The frame is drawn here in the card's own measures, so it is sharp on any screen and costs no texture. The picture is one sheet of frames (`tools/asset_generation/cards/`), blended from one to the next, in memory only while the card is up. Its finish, its light and its sound are the INTERFACE milestone's.

**Signals**
- `signal covers`
- `signal closed`

**Constants / tuning**
- `KINDS` = `{"dress": Color8(232, 170, 38)}`
- `CARD` = `Vector2(1000.0, 1400.0)`
- `FRAME` = `Vector2(868.0, 992.0)`
- `WINDOW` = `Rect2(66.0, 150.0, 868.0, 922.0)`
- `SEAL_AT` = `Vector2(500.0, 1072.0)`
- `WORDS` = `Rect2(92.0, 1150.0, 816.0, 188.0)`
- `FOOT` = `18.0`
- `LETTERS` = `40.0`
- `TALLEST` = `0.94`
- `GRID` = `Vector2i(2, 2)`
- `SHEETS` = `9`
- `VEIL` = `preload("res://godot/shaders/event_card_veil.gdshader")`
- `FULL` = `Vector3(0.42, 2.55, 0.46)`
- `BRIEF` = `Vector3(0.30, 1.05, 0.40)`

**Public API**
- `func open(kind: String, title: String, lines: Array[String], picture: String, from: Vector2, backwards: bool = false) -> void:`
- `func is_open() -> bool:`
- `func skip() -> void:`

---

### `fog_of_war_overlay.gd`

`class_name FogOfWarOverlay` · extends `Node2D` · 209 lines

`godot/scripts/ui/fog_of_war_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `TILE_HALF_W` = `128.0`
- `TILE_HALF_H` = `64.0`
- `FOG_COLOR` = `Color(0.04, 0.04, 0.09, 0.93)`
- `FADE_RINGS` = `12`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public API**
- `func setup(visual_offset: Vector2, room_size: Vector2i) -> void:`
- `func reveal_around(center: Vector2i, radius: int) -> void:`
- `func reset_fog() -> void:`
- `func add_peek_reveal(cell: Vector2i) -> void:`
- `func reset_peek_reveals() -> void:`
- `func is_cell_revealed(cell: Vector2i) -> bool:`
- `func set_board3d(board: Node3D) -> void:`

---

### `main_menu_panel.gd`

`class_name MainMenuPanel` · extends `WindowBase` · 170 lines

`godot/scripts/ui/main_menu_panel.gd`

> PAUSE-MENU-01: First concrete menu built on WindowBase.

**Signals**
- `signal reset_requested`
- `signal settings_requested`
- `signal controls_requested`
- `signal showcase_requested`
- `signal load_requested`

**Constants / tuning**
- `SHORT_SCREEN_HEIGHT` = `560.0`

**Public API**
- `func open() -> void:`

---

### `modal_stack.gd`

`class_name ModalStack` · 46 lines

`godot/scripts/ui/modal_stack.gd`

> ModalStack — single source of truth for what Escape targets next. Root cause this replaces: Escape (`ui_pause`) was handled unconditionally in InputController._input(), which runs before room.gd's own _unhandled_input() — so a context menu's own Escape-aware check never got a chance to run, and Escape always opened the Main Menu instead of cancelling whatever was actually on top (2026-07-22 bug report). Any modal — a WindowBase panel, the grenade context menu, a future sub-menu — pushes its own close callable when it opens and is removed when it closes, by whatever path (Escape, its own Cancel/Back button, an outside click). Escape always targets the top of the stack, so nested menus (Main Menu -> Controls, or a world context menu opened over gameplay) close in the right order on successive presses instead of every Escape independently racing to open the Main Menu.

**Public API**
- `func push(close_callable: Callable) -> void:`
- `func remove(close_callable: Callable) -> void:`
- `func is_empty() -> bool:`
- `func handle_escape() -> bool:`

---

### `options_panel.gd`

`class_name OptionsPanel` · extends `WindowBase` · 154 lines

`godot/scripts/ui/options_panel.gd`

> OPTIONS-01 (Director, 2026-10-08): the Options window, opened from the Main Menu (Escape). Holds the player's choices that persist in `user://settings.cfg`: - Frame rate: 30 (default) / 60 / uncapped — `FrameRate` (no choice under 30, see its header). - Language: every `Localization.supported_locales` entry — `Localization.set_language()`, which also saves it. Built in code like `MainMenuPanel` and `ControlsPanel`; texts are rebuilt on a language change.

**Public API**
- `func open() -> void:`

---

### `panel_base.gd`

`class_name PanelBase` · 53 lines

`godot/scripts/ui/panel_base.gd`

> PANEL-01: Base class for all panels and windows. Provides open/close state management and signal hooks. Background slot (background child) is designed to be replaced by TextureRect/AnimatedSprite2D later.

**Signals**
- `signal opened`
- `signal closed`

**@export**
- `title: String = ""`

**Public API**
- `func open() -> void:`
- `func close() -> void:`
- `func is_open() -> bool:`

---

### `selection_overlay.gd`

extends `Node2D` · 59 lines

`godot/scripts/ui/selection_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `COLOR_PINK` = `Color(0.90, 0.10, 0.45, 1.0)`
- `LINE_W` = `4.0`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var visual_offset: Vector2 = Vector2.ZERO`

**Public API**
- `func set_selected(cell: Vector2i) -> void:`
- `func set_board3d(board: Node3D) -> void:`

---

### `showcase_panel.gd`

`class_name ShowcasePanel` · extends `WindowBase` · 221 lines

`godot/scripts/ui/showcase_panel.gd`

> ACTOR_MASTER_PLAN D20/Part 5a — Showcase screen. First concrete Part 5 (live 3D inspection window) application: a live SubViewport with a real Camera3D shows an imported mesh (D12's imported-mesh path, proven by shotgun_preview_spike.gd) filling most of the screen, auto-rotating slowly (D10's "auto-spin" option). Name/info sits in a separate area, laid out adaptively — a bottom strip in portrait (9:16), a side panel in landscape (16:9) — per D20. Breakpoint value and info content are both first-cut choices, not final (§7 open question #14). The object here (Shotgun Short Stock, D18's objects-track first case) is hardcoded for this first cut — no ShowcaseItem registry exists yet; that is exactly the kind of thing D19 says not to build before proving the mechanism works.

**Constants / tuning**
- `MODEL_PATH` = `"res://ASSETS/ISOMETRIC/source_assets/imported_models/quaternius_ultimate_guns_pack/extracted/Shotgun Short Stock.glb"`
- `ELEVATION_DEG` = `30.0`
- `AZIMUTH_START_DEG` = `45.0`
- `SPIN_DEG_PER_SEC` = `36.0`
- `PORTRAIT_ASPECT_CUTOFF` = `1.0`

**Public API**
- `func open() -> void:`

---

### `tile_labels_overlay.gd`

extends `Node2D` · 63 lines

`godot/scripts/ui/tile_labels_overlay.gd`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `FONT_SIZE` = `40`
- `COLOR_LABEL` = `Color(0.0, 0.0, 0.0, 1.0)`
- `COLOR_SHADOW` = `Color(1.0, 1.0, 1.0, 0.60)`
- `GroundCanvas3DRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`

**Public vars**
- `var visual_offset: Vector2 = Vector2.ZERO`
- `var room_w: int = 0`
- `var room_h: int = 0`

**Public API**
- `func set_board3d(board: Node3D) -> void:`

---

### `top_bar_panel.gd`

`class_name TopBarPanel` · extends `"res://godot/scripts/ui/panel_base.gd"` · 63 lines

`godot/scripts/ui/top_bar_panel.gd`

**Public vars**
- `var btn_end_turn: Button`
- `var btn_reset: Button`
- `var btn_fullscreen: Button`
- `var btn_viewport: Button`
- `var btn_numbers: Button`
- `var chk_auto_end_turn: CheckBox`
- `var lbl_ap: Label`
- `var lbl_alert: Label`
- `var lbl_end_turn: Label`

**Public API**
- `func open() -> void:`
- `func close() -> void:`

---

### `window_base.gd`

`class_name WindowBase` · extends `"res://godot/scripts/ui/panel_base.gd"` · 24 lines

`godot/scripts/ui/window_base.gd`

> PANEL-01: Base class for all windows (panels with close semantics). Extends PanelBase with close_requested signal and pause handling.

**Signals**
- `signal close_requested`

**@export**
- `pausable: bool = false`

**Public API**
- `func request_close() -> void:`

---

## world/

### `room_builder.gd`

`class_name RoomBuilder` · 580 lines

`godot/scripts/world/builders/room_builder.gd`

> RoomBuilder Orchestrates room construction, tile placement, and perspective transformations. Handles loading maps, building layouts, caching blocked cells, and coordinate rotations.

**Constants / tuning**
- `FloorOpeningsRef` = `preload("res://godot/scripts/geometry/floor_openings.gd")`
- `WALL_BASE_Z_INDEX` = `8`
- `INVALID_CELL` = `Vector2i(-1, -1)`

**Public vars**
- `var room: Node`
- `var MapCompilerClass = preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `var PropDefClass = preload("res://godot/scripts/systems/prop_def.gd")`
- `var PropRegistryClass = preload("res://godot/scripts/systems/prop_registry.gd")`

**Public API**
- `func build_from_layout(layout: Dictionary, room_size: Vector2i) -> void:`
- `func get_blocked_cells() -> Dictionary:`
- `func get_exit_cells() -> Array[Vector2i]:`
- `func get_light_sources() -> Array:`
- `func build_navigation_blocked_cells(guards: Array) -> Array[Vector2i]:`

---

### `agent_cover_controller.gd`

extends `RefCounted` · 273 lines

`godot/scripts/world/controllers/agent_cover_controller.gd`

> AgentCoverController: when the Agent puts himself behind a cover, which one, and when he comes out at its end (MOVEMENT §11.10; Director, 2026-12-26). By himself, as he stops beside a wall as tall as he is, in black or with a guard after him: pressed to it, by the end he would look round. Out at that end only for a target he can shoot from there, back once he has fired or let it go; or for a look, when he is told to (`look`). What he does with his body is the figure's (`ActorCoverStance3D`), what covers him is `CoverQuery`'s. Behind a low one (a table, a sill) he waits on one knee, and goes straight up to shoot over it. With his hands empty or with any gun; from cover to cover he is at the next one while he still comes to a halt there. No `class_name`: preload it.

**Constants / tuning**
- `CoverQueryRef` = `preload("res://godot/scripts/world/cover_query.gd")`
- `OUT_MOST_DEG` = `45.0`
- `OUT_BACK_DEG` = `15.0`

**Public vars**
- `var room = null`
- `var stay_out_s: float = 0.5`
- `var look_s: float = 1.2`

**Public API**
- `func looks() -> Array[Vector2i]:`
- `func looks_over() -> bool:`
- `func look(way: Vector2i = Vector2i.ZERO) -> bool:`
- `func tick(delta: float) -> void:`
- `func goes_by_cover(path: Array[Vector2i]) -> bool:`
- `func throw_plan(target: Vector2i) -> Dictionary:`
- `func shot_plan(target: Vector2i) -> Dictionary:`
- `func throw_cell(target: Vector2i) -> Vector2i:`
- `func ready_to_throw(target: Vector2i) -> bool:`
- `func shot_cell(target: Vector2i) -> Vector2i:`

---

### `agent_menu_controller.gd`

extends `RefCounted` · 129 lines

`godot/scripts/world/controllers/agent_menu_controller.gd`

> AgentMenuController: what the Agent can do where he is, in one list (`actions`), over him when he is clicked or tapped (Director, 2026-12-28: *"um menu contextual no próprio agente, que permita escolher coisas tipo 'espiar' e outras atividades que já existem como lançar granadas"*). Only what he can do there and then is in it, first what the place gives him. Each row is the call its key makes, so nothing here decides anything; the HUD's action bar shows the same list (INTERFACE Part 5). The hitbox is the GU he is in, as an enemy's and a grenade's is theirs. No `class_name`: preload it.

**Constants / tuning**
- `GAP_PX` = `30.0`
- `WEAPONS` = `{ "pistol": "ui.agent_menu.pistol", "shotgun": "ui.agent_menu.shotgun", "assault_rifle": "ui.agent_menu.rifle", "sniper_rifle": "ui.agent_menu.sniper", "grenade_launcher_phmpzcngoa": "ui.agent_menu.launcher", "baseball_bat_i2jcd3w8gh": "ui.agent_menu.club", }`
- `DRESSES` = `{TripoFigure.OWN_DRESS: "ui.agent_menu.uniform", "black": "ui.agent_menu.stealth"}`

**Public vars**
- `var room = null`

**Public API**
- `func open() -> bool:`
- `func is_open() -> bool:`
- `func tick() -> void:`
- `func actions() -> Array[Dictionary]:`
- `func weapons() -> Array[Dictionary]:`

---

### `agent_shot_controller.gd`

`class_name AgentShotController` · 1066 lines

`godot/scripts/world/controllers/agent_shot_controller.gd`

> AgentShotController — WEAPON_MASTER_PLAN §6c: THE AGENT SHOOTS. The Director's own scoping of the wave (2026-08-16): *"O que a gente quer testar agora é só a mecânica de mirar da GU A para a GU B e o tiro acertar a parede C atrás. Pra isso só precisamos de um inimigo em qualquer posição, e ao clicar nele + 'disparar', como fizemos com a granada, o agente atira, e por falta de outra opção, erra sempre o alvo (por enquanto)."* THIS IS D25 LITERALLY — a shot always targets an ACTOR, picked through the same contextual menu the grenade already uses. It is NOT §5c's aim mode: D31's weapon slots and `S` key and D32's Tab-cycled target list with a visible hit percentage are combat-phase surface, explicitly out of this wave. D32 later replaces this menu AS A UI while leaving D25's principle untouched, so nothing here is written to survive it — the parts worth keeping are the roll (ShotHitRoll), the origin (Agent.muzzle_origin()) and the off-axis aim (BlastCalculator's aim_offset_deg), all of which live outside this file. WHAT IT REUSES RATHER THAN REBUILDS, which is most of it: §6c's own audit found that everything downstream of a miss shipped in July. The pellet selection, the impact resolution, D30's punch ladder, the bullet marks, the face-local soot and the whole decal pipeline are called here exactly as WeaponBenchController calls them. What is genuinely new is that a shot now leaves an ACTOR AT A POSITION and that something is drawn between the muzzle and the wall. WHY IT IS A SECOND CONTROLLER AND NOT A BRANCH INSIDE WeaponBenchController: that one owns static props placed on a bench — it holds `_weapons` rows with their own GU cells, facings and shot counters, and PLAYGROUND retired every one of them on 2026-08-17. Threading an actor through its prop model would have meant a fake prop standing in for the agent, which is the substitution this project's evidence rules ban. The bench file stays as it is, unused by PLAYGROUND but intact for its calibration history (§6b). 2026-11-23 — THE SHOT IN STAGES (Director: *"Durante o jogo vamos pausar em cada etapa"*), each one a pause for the player. This is D32-D34's flow (the nearest target first, any other one chosen, the trigger a second input) with this file's menu as its surface until the HUD's buttons (INTERFACE Part 5); see `Flow` below.

**Constants / tuning**
- `RubblePresetsRef` = `preload("res://godot/scripts/systems/destruction/rubble_presets.gd")`
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `DroppedWeaponsRef` = `preload("res://godot/scripts/geometry/dropped_weapons3d.gd")`
- `ShotResolverClass` = `preload("res://godot/scripts/world/controllers/shot_resolver.gd")`
- `SHOOTER_TAG` = `"AGENTSHOT"`
- `WEAPON_ID` = `"shotgun"`
- `MENU_GAP_ABOVE_PX` = `30.0`
- `GUARD_TOP_PX` = `72.0`
- `GRIP_AIMED` = `"_aimed"`
- `GRIP_LOWERED` = `""`
- `STANCE_HIP` = `"hip"`
- `STANCE_AIMED` = `"aimed"`
- `READY_WAIT_MAX_S` = `5.0`
- `SWING_FPS` = `24.0`
- `SWING_IMPACT_FRAME` = `15.0`
- `FALL_REACH` = `{ "club_ko_back": [[1.30, 0.11, 0.13, 0.26], [1.25, 0.13, 0.51, 0.17], [1.01, 0.14, 0.13, 0.63], [0.53, 0.06, 0.26, 0.92], [0.50, 0.07, 0.25, 0.89], [0.53, 0.17, 0.04, 0.75]], "club_ko_front": [[0.53, 0.56, 0.06, 0.33], [0.50, 0.09, 0.21, 0.92], [0.54, 0.09, 0.20, 0.95]], }`
- `BLOW_WEAK` = `"weak"`
- `BLOW_STRONG` = `"strong"`
- `BLOW_DISARM` = `"disarm"`
- `DROP_CLEAR_GU` = `0.2`
- `DROP_MOST_GU` = `0.42`
- `STRIKE_AP` = `1`
- `SUPER_AP` = `2`

**Public vars**
- `var room = null`
- `var knockout_chance: float = 0.4`
- `var disarm_chance: float = 0.35`
- `var super_kill_chance: float = 0.25`

**Public API**
- `func select_or_cycle(weapon_id: String) -> void:`
- `func choose_weapon(weapon_id: String) -> void:`
- `func arrived() -> bool:`
- `func put_away() -> void:`
- `func make_way_for_grenade() -> void:`
- `func free_hands() -> bool:`
- `func held_launcher() -> bool:`
- `func target_cell() -> Vector2i:`
- `func fits_a_wall() -> bool:`
- `func is_targeting() -> bool:`
- `func click_enemy(index: int) -> void:`
- `func trigger() -> bool:`
- `func choose_stance(stance: String) -> bool:`
- `func is_firing() -> bool:`
- `func is_busy() -> bool:`
- `func weapon_id() -> String:`
- `func in_hand() -> bool:`
- `func holds_club() -> bool:`
- `func has_target() -> bool:`
- `func set_attachment(attachment_id: String) -> void:`
- `func cycle_attachment() -> void:`
- `func set_weapon(weapon_id: String) -> void:`
- `func hit_test(screen_pos: Vector2) -> int:`
- `func open_menu_for(index: int) -> void:`
- `func cancel_active() -> void:`
- `func fire_at_active(stance: String = "") -> void:`
- `func swing_at(guard_index: int, blow: String, fall: int = 0, special: bool = false, kills: bool = false) -> bool:`
- `func strike_approach(index: int) -> Dictionary:`
- `func can_super_strike(index: int) -> bool:`
- `func strike_active(special: bool) -> void:`
- `func blow_for(undetected: bool, special: bool, heavy: bool, shows_weapon: bool, down_roll: float, disarm_roll: float) -> String:`

---

### `as_he_is.gd`

extends `RefCounted` · 137 lines

`godot/scripts/world/controllers/as_he_is.gd`

> AsHeIs: a gesture of the Agent's made in the pose he is in, without getting up for it (MOVEMENT §11.6 step 8; Director, 2027-01-01): on his knee he stays on it, at a cover he kneels at he stays at it, and what wants his knee at a tall wall he goes down for where he is. What lies or stands another way than that cover he comes off it for, still on his knee. What is too high for his knee he gets up for, and goes back down. It holds his cover still meanwhile (`ActorPose.gesturing`); the gesture's own scene is worked out from `pose()`. No `class_name`: preload it.

**Constants / tuning**
- `SETTLES_S` = `3.0`
- `UPRIGHT` = `"crouch"`

**Public API**
- `func down(step: Vector2i) -> bool:`
- `func off(step: Vector2i) -> bool:`
- `func still() -> bool:`
- `func pose() -> Animation:`
- `func plays(clip: Animation) -> Callable:`
- `func up() -> void:`
- `func back() -> void:`

---

### `body_search.gd`

extends `RefCounted` · 130 lines

`godot/scripts/world/controllers/body_search.gd`

> BodySearch: the Agent searches a guard who lies, knocked out or dead, tied or not, and puts what he finds in his pocket, or in the pack when he has it on (MOVEMENT §11.3's I5). A test in the game: no row of the menu, no AP, and nothing goes into what he carries yet (GAMEPLAY-01); the scenario step `search <guard>` plays it. How he moves is worked out by `SearchScene` from how the man lies, a few milliseconds a frame before it begins; the side there is room on and the cell he ends in are found as `ZipTies` finds them. On his knee, or kneeling at a cover, he goes there low and is on his knee again at the end (`AsHeIs`).

**Constants / tuning**
- `SearchSceneRef` = `preload("res://godot/scripts/geometry/search_scene.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `ZipTiesRef` = `preload("res://godot/scripts/world/controllers/zip_ties.gd")`
- `PackDrawRef` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `AGENT_CLIP` = `"search_agent"`
- `LEAVE_CLIP` = `"search_leave"`
- `GUARD_CLIP` = `"searched_%d"`
- `CARD_M` = `Vector3(0.060, 0.095, 0.008)`

---

### `capture_controller.gd`

extends `Node` · 251 lines

`godot/scripts/world/controllers/capture_controller.gd`

> CaptureController — the camera and the screen while a CAPTURE drives them (CAPTURE_RAILS_MASTER_PLAN §5-§6). Dev tooling: created on first use by `Room.capture()` (a scenario op), never in play. - `apply_profile()`: the framing, the window, the HUD (through the facade, R5), and CAPTURE MODE — gameplay may no longer move the camera (`CameraController.capture_locked`: focus_on, the enemy-phase tween, a re-centre, the player's drag / pinch are refused, logged once each). The shake stays unless `set_shake(false)`. - `frame()`: anchors -> world boxes (`MapLayout`) -> a pose (`CaptureFramer`) -> the camera (`Room.set_capture_view()`). - `frame_check()`: the last framed boxes through the REAL camera (`Board3DLive.screen_of_world()`), so the framer is checked against the board, not against itself.

**Constants / tuning**
- `CaptureFramerRef` = `preload("res://godot/scripts/systems/capture/capture_framer.gd")`
- `CaptureProfilesRef` = `preload("res://godot/scripts/systems/capture/capture_profiles.gd")`
- `MapLayoutRef` = `preload("res://godot/scripts/world/maps/map_layout.gd")`
- `TITLE_BAR_PX` = `28`

**Public vars**
- `var room: Node = null`
- `var profile: Dictionary = {}`
- `var active: bool = false`
- `var last_frame: Dictionary = {}`
- `var holds_started: Array = []`
- `var rail_frame: int = 0`
- `var rail_done: bool = true`

**Public API**
- `func setup(p_room: Node) -> void:`
- `func apply_profile(name: String, shape: String = "") -> String:`
- `func set_hud(on: bool) -> void:`
- `func set_shake(on: bool) -> void:`
- `func frame(targets: Array, mode: String, view: String = "") -> String:`
- `func frame_check(name: String) -> Dictionary:`
- `func play_rail(rail: Dictionary) -> String:`

---

### `chokehold.gd`

extends `RefCounted` · 224 lines

`godot/scripts/world/controllers/chokehold.gd`

> Chokehold: the Agent takes a guard from behind or from his side, never from the front (MOVEMENT §4.2; a test in the game, 2026-12-29). No row of the menu and no AP yet: GAMEPLAY-01 owns them; the scenario step `choke <guard>` plays it. The two bodies' clips are one scene (`chokehold_build.py`), started on the same frame, each told from its own cell. Two endings (Director, 2026-12-29). With room at his left, or else at his right, the guard goes down on his knees where he is and is laid over to that side, and the Agent ends in the cell he began in. Without it he is laid on his back across both cells, his head in the Agent's, who gets up and steps into another one, the first that is free. From the side (2026-12-30) an opening of its own turns him round as the arm lands; on JOIN_S it is the scene from behind. The NECK SNAP (Director, 2026-12-30: "Ele só pega a cabeça do cara, gira pra um dos lados com firmeza, e deixa o corpo desabar pra qualquer lado") is `snap`: he is dead, and nobody lays him down. Scenario step `snap <guard>`; the clips are `chokehold_build.py`'s (SNAP=1) and `snap_fall.py`'s.

**Constants / tuning**
- `AGENT_CLIP` = `"choke_agent"`
- `GUARD_CLIPS` = `{"male": "choke_guard", "female": "choke_guard_f"}`
- `LEAVE_CLIP` = `"choke_leave_"`
- `SIDES` = `{ "left": {"agent": "choke_agent_side", "guard": {"male": "choke_guard_side", "female": "choke_guard_side_f"}, "reach": [0.3, 0.2, 0.7, 0.3]}, "right": {"agent": "choke_agent_side_r", "guard": {"male": "choke_guard_side_r", "female": "choke_guard_side_r_f"}, "reach": [0.3, 0.2, 0.3, 0.7]}, }`
- `FROM_CLIP` = `"choke_agent_from_"`
- `FROM_GUARD_CLIPS` = `{"male": "choke_guard_from_%s", "female": "choke_guard_from_%s_f"}`
- `TALL` = `"_t"`
- `HERS` = `"_w"`
- `STEP` = `"_on"`
- `STEP_GU` = `0.23`
- `STEP_FROM_S` = `44.0 / 24.0`
- `STEP_TO_S` = `90.0 / 24.0`
- `JOIN_S` = `36.0 / 24.0`
- `FORK_S` = `190.0 / 24.0`
- `LOCKED_S` = `0.4`
- `OUT_S` = `8.0`
- `SNAP_CLIP` = `"snap_agent"`
- `SNAP_GUARD_CLIP` = `"snap_guard"`
- `SNAP_TOUCH_S` = `0.48`
- `SNAP_BREAK_S` = `0.08`
- `SNAP_FALL_CLIP` = `"snap_fall_"`
- `SNAP_FALLS_AS` = `"club_ko_back"`
- `BODY_REACH` = `[0.3, 1.1, 0.4, 0.4]`

---

### `control_use.gd`

extends `RefCounted` · 111 lines

`godot/scripts/world/controllers/control_use.gd`

> ControlUse: the Agent works a lever, a valve or a terminal beside it (MOVEMENT §11.3's I2, I3 and I4). A test in the game: no row of the menu, no AP and nothing it does yet; the scenario steps `control <kind> <n|e|s|w>` and `use_control` play it. Used again, it goes back. How he moves is worked out by `ControlScene` from where the thing is. On his knee he works what he reaches from it (`AsHeIs`), and gets up for the rest.

**Constants / tuning**
- `ControlSceneRef` = `preload("res://godot/scripts/geometry/control_scene.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `Control3DRef` = `preload("res://godot/scripts/geometry/control3d.gd")`
- `CLIP` = `"use_control"`
- `GU_M` = `1.6`
- `ON_WALL_M` = `1.3`
- `ON_FLOOR_M` = `GU_M`
- `ON_DESK_M` = `0.19`

---

### `debug_tools_controller.gd`

`class_name DebugToolsController` · 165 lines

`godot/scripts/world/controllers/debug_tools_controller.gd`

> DEBUG-02: Debug tools controller — handles F2/F3/F4 debug toggles and voxel nudging. Extracted from room.gd (Task 03 modularization). Signals room on mode changes; room holds references to debug overlays and toggles.

**Public vars**
- `var room: Node`

**Public API**
- `func toggle_map_loader_panel() -> void:`
- `func create_map_loader_button() -> void:`
- `func create_grenade_button() -> void:`
- `func create_dress_button() -> void:`
- `func attach_board3d(live: Node3D) -> void:`
- `func toggle_voxel_ruler_overlay() -> void:`
- `func toggle_nudge_mode() -> void:`
- `func apply_nudge(delta: Vector2) -> void:`
- `func reset_nudge() -> void:`
- `func try_change_posture(new_posture: Agent.Posture) -> void:`
- `func is_nudge_mode_active() -> bool:`

---

### `device_use.gd`

extends `RefCounted` · 141 lines

`godot/scripts/world/controllers/device_use.gd`

> DeviceUse: the Agent, on his feet, on his knee or at his cover, as he is, takes a small device out, uses it and puts it away (MOVEMENT §11.3's H6 and H7). A test in the game: no row of the menu, no AP, and the device does nothing yet (GAMEPLAY-01); the scenario step `use_device <kind> <n|e|s|w>` plays it. How he moves is worked out by `DeviceScene`. The devices are STAND-INS, plain blocks of the right size.

**Constants / tuning**
- `DeviceSceneRef` = `preload("res://godot/scripts/geometry/device_scene.gd")`
- `PackDrawRef` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `PickUpRef` = `preload("res://godot/scripts/world/controllers/pick_up.gd")`
- `CLIP` = `"use_device"`
- `DARK` = `Color(0.13, 0.13, 0.15)`
- `RED` = `Color(0.80, 0.14, 0.11)`
- `PALE` = `Color(0.72, 0.74, 0.76)`
- `KEY` = `Vector3(0.016, 0.008, 0.016)`
- `PARTS` = `{ "remote": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, -0.12, 0.5), Vector3(0.7, 0.42, 0.12)]], "spray": [[PALE, Vector3(0.0, -0.08, 0.0), Vector3(1.0, 0.84, 1.0)], [RED, Vector3(0.0, -0.10, 0.0), Vector3(1.03, 0.42, 1.03)], [DARK, Vector3(0.0, 0.42, 0.0), Vector3(0.45, 0.16, 0.45)]], "detonator": [[DARK, Vector3(0.0, -0.05, 0.0), Vector3(1.0, 0.9, 1.0)], [RED, Vector3(0.0, 0.45, 0.0), Vector3(0.6, 0.1, 0.6)], [PALE, Vector3(-0.40, 0.80, 0.0), Vector3(0.12, 0.65, 0.12)]], "phone": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.0, 0.52), Vector3(0.88, 0.86, 0.1)]], "radio": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.18, 0.5), Vector3(0.7, 0.3, 0.1)], [DARK, Vector3(-0.32, 0.72, 0.0), Vector3(0.16, 0.45, 0.25)]], "drone": [[DARK, Vector3.ZERO, Vector3.ONE], [PALE, Vector3(0.0, 0.12, 0.5), Vector3(0.42, 0.5, 0.12)]], }`

---

### `grenade_controller.gd`

`class_name GrenadeController` · 2262 lines

`godot/scripts/world/controllers/grenade_controller.gd`

> GrenadeController — the grenade, whole: the grenades on the map (`_grenades`, each one's `GrenadeProp` mesh under "prop"), AIM MODE (pick a target inside the throw range, the preview), the throw (the agent's raise / release, the flight, the hop and the roll), the fuse effects and the detonation pipeline (prediction, presenter, hit-stop, the committed stages). Renamed from `TestZoneController` on 2026-11-11 (HERITAGE T1): it began 2026-07-21 as the TEST ZONE's "Detonar" on a bench prop and grew into the game's grenade. The flight is still a 2D parabola in screen pixels (`ThrowArcOverlay`); HERITAGE T2 W5 moves it to world state. Delegates to room for shared state, same extraction pattern as SelectionController.

**Constants / tuning**
- `CoverQueryRef` = `preload("res://godot/scripts/world/cover_query.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `GrenadeRollRef` = `preload("res://godot/scripts/systems/grenade_roll.gd")`
- `BLAST_IGNITES_LIQUID_GU` = `3.0`
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `GrenadePropClass` = `preload("res://godot/scripts/overlays/grenade_prop.gd")`
- `DetonationPlanBuilderClass` = `preload("res://godot/scripts/systems/destruction/detonation_plan_builder.gd")`
- `DetonationPresenterClass` = `preload("res://godot/scripts/systems/destruction/detonation_presenter.gd")`
- `NO_CELL` = `Vector2i(-1, -1)`
- `DEFAULT_TARGET_AHEAD` = `3`
- `THROW_PROFILE_ENV` = `"INFILTRAITOR_THROW_PROFILE"`
- `MENU_GAP_ABOVE_PX` = `30.0`
- `BOMB_ID` = `GrenadePropClass.BOMB_ID`
- `FUSE_AIM_INTENSITY` = `0.3`
- `FACING_WAIT_MAX_S` = `5.0`
- `OUT_OF_THE_END_GU` = `0.7`
- `THROW_CLEARANCE_PX` = `30.0`
- `BOWL_HAND_GU` = `Vector2(0.4, 0.38)`
- `BOWL_REST_S` = `0.35`
- `BOWL_TURNS_MOST` = `6.0`
- `SLOW_STEP_MS` = `30.0`
- `PERSIST_BUDGET_CHECK` = `64`

**Public vars**
- `var room: Node`
- `var throw_range_gu: float = 7.0`
- `var throw_range_penalty_gu: Dictionary = { Agent.Posture.STANDING: 0.0, Agent.Posture.CROUCHING: 2.0, Agent.Posture.PRONE: 4.0, }`
- `var throw_range_skill_bonus_gu: float = 0.0`
- `var aim_dome_radius_gu: float = 2.0`
- `var throw_duration_s: float = 0.6`
- `var grenade_cook_s: float = 1.0`
- `var prepare_budget_us: int = 6000`
- `var throw_prediction_timeout_s: float = 1.0`
- `var predict_budget_ms: float = 4.0`
- `var cook_budget_ms: float = 14.0`
- `var SHAKE_SECONDS: float = 1.0`
- `var SHAKE_AMPLITUDE_PX: float = 12.0`
- `var burst_lead_frames: int = 3`
- `var blast_pop_height_px: float = 20.0`
- `var blast_pop_frames: int = 3`
- `var bowl_near_gu: float = 2.5`
- `var hit_stop_frame_budget_us: int = 110000`

**Public API**
- `func is_targeting() -> bool:`
- `func effective_throw_range_gu() -> float:`
- `func clear() -> void:`
- `func add_grenade(gu_cell: Vector2i) -> void:`
- `func on_view_changed() -> void:`
- `func hit_test(screen_pos: Vector2) -> int:`
- `func open_menu_for(index: int) -> void:`
- `func fuse_fx_start(grenade: Dictionary, intensity: float, hand: bool) -> void:`
- `func fuse_fx_set(grenade: Dictionary, intensity: float, hand: bool = false) -> void:`
- `func fuse_fx_stop(grenade: Dictionary) -> void:`
- `func fuse_fx_fade(grenade: Dictionary, seconds: float) -> void:`
- `func fuse_fx_tick(dt: float) -> void:`
- `func enter_grenade_mode() -> void:`
- `func hover_target() -> void:`
- `func handle_targeting_click(cell: Vector2i) -> bool:`
- `func choose_target(cell: Vector2i) -> void:`
- `func execute_grenade_throw() -> void:`
- `func launcher_held() -> bool:`
- `func aim_tick(delta: float) -> void:`
- `func launcher_arc_tick() -> void:`
- `func cancel_targeting() -> void:`
- `func probe_throw_clamp(targets: Array) -> void:`
- `func probe_pick() -> void:`
- `func chosen_cell() -> Vector2i:`
- `func is_in_targeting_mode() -> bool:`
- `func is_blast_playing() -> bool:`
- `func detonate_active() -> void:`
- `func cancel_preproduction() -> void:`
- `func cancel_active() -> void:`

---

### `input_controller.gd`

`class_name InputController` · 228 lines

`godot/scripts/world/controllers/input_controller.gd`

> INPUT-01: Input controller — dispatches mapped input actions to signals. Extracted from room.gd to provide a single source of truth for input bindings and enable rebinding without touching gameplay code. Signals are emitted here; room.gd connects and handles the resulting actions.

**Signals**
- `signal posture_lower_requested`
- `signal posture_raise_requested`
- `signal view_mode_requested(mode: String)`
- `signal peek_initiated`
- `signal movement_input_requested(direction: Vector2i, is_large_step: bool)`
- `signal debug_command_requested(command: String)`
- `signal screenshot_requested`
- `signal pause_requested`
- `signal grenade_mode_requested`
- `signal grenade_throw_requested`
- `signal grenade_cancel_requested`
- `signal weapon_select_requested(weapon_id: String)`
- `signal attachment_cycle_requested`
- `signal dress_change_requested`

**Public vars**
- `var room: Node`

---

### `liquid_rules_controller.gd`

extends `RefCounted` · 404 lines

`godot/scripts/world/controllers/liquid_rules_controller.gd`

> LiquidRulesController — the per-liquid rules of M6 F5 on the open map (Director, 2026-10-18: "pode construir as oito regras com os padroes propostos", plus "o nuclear ilumina levemente o ambiente (fosforescente)"). The rules themselves are pure (`LiquidAgentStatus`, `LiquidSurfaceState`, `LiquidCorrosion`, `LiquidGlow`); this is where they meet the world: 1. LAVA is a light (warm) and IGNITES: a flammable body it touches catches fire, and so does the agent who steps in; the flammable VOXELS it touches catch too (`VoxelFire`: embers, spreading to flammable neighbours, then eaten or charred by the material's `burn_consumption`). 2. OIL in flames sets the AGENT on fire (2 turns, +0.25 dose a turn; water puts it out). 3. ACID dissolves metal it touches (a grating's bars fall, and the plane's grate opens) and marks floor and curb; a marked voxel is WEAKENED (`VoxelWeakness`: a round lands on it twice as hard, a blast ring takes it whole). 4. TOXIC dissolves paper, cardboard and cloth. 5. CRYOGENIC chills the agent (AP lost) and freezes the water it touches into walkable, slippery ice. 6. LAVA CRUST plates are walkable; 3 turns after the first step they break. 7. NUCLEAR glows faintly cool around itself, and the agent it doses glows (a tactical light). 8. BIOHAZARD stains the agent for 5 turns. 9. QUICKSAND sinks a still agent a voxel a turn; deep, it holds and kills. Order inside a liquid turn (`liquid_turn`, after the oil fire's own turn, before the planes tick): the lava lights what it touches, the cold freezes, the plates age, the corrosives eat, the glows follow their body. Every world write a rule makes goes the way a blast's does (base-recorded, the dirty pass, the board's commit, the support rule, the world revision).

**Constants / tuning**
- `LiquidAgentStatusRef` = `preload("res://godot/scripts/systems/liquid_agent_status.gd")`
- `LiquidSurfaceStateRef` = `preload("res://godot/scripts/systems/liquid_surface_state.gd")`
- `LiquidCorrosionRef` = `preload("res://godot/scripts/systems/liquid_corrosion.gd")`
- `LiquidGlowRef` = `preload("res://godot/scripts/systems/liquid_glow.gd")`
- `LiquidFireLightsRef` = `preload("res://godot/scripts/systems/liquid_fire_lights.gd")`
- `LiquidRegistryRef` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `VoxelFireRef` = `preload("res://godot/scripts/systems/voxel_fire.gd")`
- `ParticleMathRef` = `preload("res://godot/scripts/geometry/particle_math.gd")`
- `VoxelWeaknessRef` = `preload("res://godot/scripts/systems/destruction/voxel_weakness.gd")`
- `LightSourceClass` = `preload("res://godot/scripts/systems/lighting/light_source.gd")`
- `MAX_EMBERS_PER_TURN` = `24`
- `BURN_TINT` = `Color(1.0, 0.45, 0.08, 0.55)`
- `MARK_TINT` = `Color(0.55, 0.04, 0.04, 0.45)`
- `GLOW_TINT` = `Color(0.55, 1.0, 0.35, 0.35)`

**Public vars**
- `var room: Node = null`
- `var status = LiquidAgentStatusRef.new()`

**Public API**
- `func reset() -> void:`
- `func surface_for(gameplay: Dictionary, plane: RefCounted) -> RefCounted:`
- `func add_body(index: int, kind: String, body: Dictionary, plane: RefCounted) -> void:`
- `func liquid_turn() -> void:`
- `func on_step(cell: Vector2i, info: Dictionary) -> void:`
- `func on_turn_end(cell: Vector2i, info: Dictionary, dose: float) -> float:`
- `func on_turn_start(cell: Vector2i, info: Dictionary) -> int:`
- `func refresh_agent_look() -> void:`

---

### `lock_use.gd`

extends `RefCounted` · 137 lines

`godot/scripts/world/controllers/lock_use.gd`

> LockUse: the Agent opens a locked door beside him with a wrench and a pick (MOVEMENT §11.3's I5). A test in the game: no row of the menu, no AP, and the door is a model on a wall that leads nowhere; the scenario steps `lock <n|e|s|w>` and `pick_lock` play it. How he moves is worked out by `LockScene` from where the keyhole is. On his knee, or at a cover, he opens it as he is (`AsHeIs`): at a wall he goes down where he stands.

**Constants / tuning**
- `LockSceneRef` = `preload("res://godot/scripts/geometry/lock_scene.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `Control3DRef` = `preload("res://godot/scripts/geometry/control3d.gd")`
- `CLIP` = `"pick_lock"`
- `DOOR` = `"door_lock"`
- `TOOLS` = `"res://ASSETS/props/controls/lockpicks.glb"`
- `GU_M` = `1.6`
- `KEYHOLE_M` = `0.92`
- `TALL_M` = `1.57`
- `COLOURS` = `{"steel": Color(0.58, 0.60, 0.63), "grip": Color(0.50, 0.09, 0.08)}`

---

### `pick_up.gd`

extends `RefCounted` · 225 lines

`godot/scripts/world/controllers/pick_up.gd`

> PickUp: the Agent takes a small thing from the floor of his cell or from a table beside it and puts it in his pocket, or in the pack when he has it on (MOVEMENT §11.3's I6). A test in the game: no row of the menu, no AP, and nothing goes into what he carries yet; the scenario steps `thing <n|e|s|w> <floor|table>` and `pick_up` play it, and `put <n|e|s|w> <floor|table>` the other way round. How he moves is worked out by `PickScene`. On his knee, or at a cover, he takes it from the floor as he is (`AsHeIs`); for a table he gets up.

**Constants / tuning**
- `PickSceneRef` = `preload("res://godot/scripts/geometry/pick_scene.gd")`
- `SmallThingRef` = `preload("res://godot/scripts/geometry/small_thing3d.gd")`
- `TripoPoseKitRef` = `preload("res://godot/scripts/geometry/tripo_pose_kit.gd")`
- `PackDrawRef` = `preload("res://godot/scripts/geometry/pack_draw.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `CLIP` = `"pick_up"`
- `GU_M` = `1.6`
- `AHEAD_GU` = `0.25`
- `INWARD_GU` = `0.07`
- `ASIDE_GU` = `0.07`

---

### `scenario_steps.gd`

extends `Node` · 1256 lines

`godot/scripts/world/controllers/scenario_steps.gd`

> ScenarioSteps — the scenario runner's ops that act on the room (`scenario_<op>()`), out of `room.gd` (HERITAGE T3, 2026-11-11). Dev tooling: created on first use by `Room.scenario_steps()`, never in play. `ScenarioRunner` calls these by name (`"scenario_" + op`); each returns whether its step completed and reaches the room's state through `room`, the way the other controllers do.

**Signals**
- `signal scenario_detonation_done(ok: bool)`

**Constants / tuning**
- `BoardProbeClass` = `preload("res://godot/scripts/systems/board_probe.gd")`
- `ZipTiesRef` = `preload("res://godot/scripts/world/controllers/zip_ties.gd")`
- `DeviceUseRef` = `preload("res://godot/scripts/world/controllers/device_use.gd")`
- `BodySearchRef` = `preload("res://godot/scripts/world/controllers/body_search.gd")`
- `ControlUseRef` = `preload("res://godot/scripts/world/controllers/control_use.gd")`
- `LockUseRef` = `preload("res://godot/scripts/world/controllers/lock_use.gd")`
- `PickUpRef` = `preload("res://godot/scripts/world/controllers/pick_up.gd")`
- `WallPressRef` = `preload("res://godot/scripts/world/controllers/wall_press.gd")`
- `ChokeholdRef` = `preload("res://godot/scripts/world/controllers/chokehold.gd")`
- `FluidPlaneRef` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `LiquidRegistryRef` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `LiquidSheet3DRef` = `preload("res://godot/scripts/geometry/liquid_sheet3d.gd")`
- `PerspectiveMapperClass` = `preload("res://godot/scripts/world/utilities/perspective_mapper.gd")`
- `MENU_READ_S` = `0.35`
- `WAYS` = `{"n": Vector2i.UP, "e": Vector2i.RIGHT, "s": Vector2i.DOWN, "w": Vector2i.LEFT}`

**Public vars**
- `var room: Node = null`

**Public API**
- `func setup(p_room: Node) -> void:`
- `func scenario_ground_check(label: String) -> bool:`
- `func scenario_cover_dump(path: String) -> bool:`
- `func scenario_world_check(label: String) -> bool:`
- `func scenario_pick_check(label: String) -> bool:`
- `func scenario_mirror_check(label: String) -> bool:`
- `func scenario_board_probe(path: String, label: String) -> Dictionary:`
- `func scenario_board_probe_store(path: String, label: String) -> Dictionary:`
- `func scenario_passages(label: String) -> bool:`
- `func scenario_occ_bench(a: Vector2i, b: Vector2i, reps: int) -> void:`
- `func scenario_shoot(index: int) -> bool:`
- `func scenario_shoot_aimed(index: int) -> bool:`
- `func scenario_draw(weapon_id: String) -> bool:`
- `func scenario_stance(stance: String) -> bool:`
- `func scenario_trigger() -> bool:`
- `func scenario_weapon(weapon_id: String) -> bool:`
- `func scenario_attach(attachment_id: String) -> bool:`
- `func scenario_shot_aim(index: int) -> bool:`
- `func scenario_shot_cancel() -> bool:`
- `func scenario_decal_wall(material_id: String, gu: Vector2i) -> bool:`
- `func scenario_reload() -> bool:`
- `func scenario_save_restore() -> bool:`
- `func scenario_view_mode(mode: String) -> bool:`
- `func scenario_perspective(direction: String) -> bool:`
- `func scenario_skylight_hit() -> bool:`
- `func scenario_struct_audit() -> bool:`
- `func scenario_struct_cut() -> bool:`
- `func scenario_flood(mode: String) -> bool:`
- `func scenario_roof_gravity() -> bool:`
- `func scenario_relight() -> bool:`
- `func scenario_throw(index: int, target: Vector2i) -> bool:`
- `func scenario_detonate(index: int) -> void:`
- `func scenario_place_guard(index: int, cell: Vector2i) -> bool:`
- `func scenario_walk_agent(cell: Vector2i) -> bool:`
- `func scenario_turn_agent(cell: Vector2i) -> void:`
- `func scenario_click(button: String, cell: Vector2i) -> void:`
- `func scenario_menu(row: String) -> bool:`
- `func scenario_key(action: String) -> bool:`
- `func scenario_agent_posture(name: String) -> bool:`
- `func scenario_new_turn() -> bool:`
- `func scenario_end_turn() -> bool:`
- `func scenario_canvas_check(label: String) -> void:`
- `func scenario_aim(cell: Vector2i) -> bool:`
- `func scenario_aim_cancel() -> bool:`
- `func scenario_alert_reset() -> bool:`
- `func scenario_guard_back(index: String) -> bool:`
- `func scenario_guard_front(index: String) -> bool:`
- `func scenario_guard_face(index: int, degrees: float) -> bool:`
- `func scenario_guard_state(index: int, state_name: String) -> bool:`
- `func scenario_guard_lean(index: int, turns: int) -> bool:`
- `func scenario_strike(index: int) -> bool:`
- `func scenario_strike_super(index: int) -> bool:`
- `func scenario_choke(index: int) -> bool:`
- `func scenario_snap(index: int) -> bool:`
- `func scenario_lay(index: int, clip: String) -> bool:`
- `func scenario_tie(index: int) -> bool:`
- `func scenario_search(index: int) -> bool:`
- `func scenario_thing(way: String, on: String) -> bool:`
- `func scenario_pick_up() -> bool:`
- `func scenario_put(way: String, on: String) -> bool:`
- `func scenario_use_device(kind: String, way: String) -> bool:`
- `func scenario_wall_button(way: String) -> bool:`
- `func scenario_press() -> bool:`
- `func scenario_control(kind: String, way: String) -> bool:`
- `func scenario_use_control() -> bool:`
- `func scenario_lock(way: String) -> bool:`
- `func scenario_pick_lock() -> bool:`
- `func scenario_swing(mode: String) -> bool:`

---

### `selection_controller.gd`

`class_name SelectionController` · 123 lines

`godot/scripts/world/controllers/selection_controller.gd`

> Selection Controller: manages tile selection, validation, and player movement attempts. Extracted from room.gd (Task 05 modularization). Delegates to room for state access (movement_overlay, selection_overlay, etc.)

**Public vars**
- `var room: Node`
- `var selected_cell: Vector2i = Vector2i(-1, -1)`

**Public API**
- `func is_selectable_cell(cell: Vector2i) -> bool:`
- `func set_selected_cell(cell: Vector2i) -> void:`
- `func handle_tile_click(cell: Vector2i) -> void:`
- `func select_cell(cell: Vector2i) -> void:`
- `func turn_agent_toward(cell: Vector2i) -> void:`
- `func try_move_to(cell: Vector2i, in_hand: bool = false) -> bool:`
- `func handle_move_click(cell: Vector2i) -> void:`

---

### `shot_resolver.gd`

`class_name ShotResolver` · extends `RefCounted` · 1218 lines

`godot/scripts/world/controllers/shot_resolver.gd`

> ShotResolver — a firearm shot's RESOLUTION, whoever fires (ENEMIES_MASTER_PLAN §12.21 A, 2026-12-19). Director, 2026-12-19: *"As armas vão funcionar como as do agente, acertando ou errando e destruindo o cenário."* So a guard's rounds go through the Agent's own path, and this file IS that path, moved out of `AgentShotController` (WEAPON_MASTER_PLAN §6c) without changing it: the plan the precook warms (`build_plan`), the to-hit roll (`roll_rounds`: forced to MISS until a hit path exists; the hit comes for both sides together at GAMEPLAY-01, his choice the same day), the rounds (`fire`: the picks, the flash at the shooter's muzzle, the kick, the tracers or the thrown body), their landing (D30's ladder, the pane roll, props), the commit (the world revision, the base records, the rubble, the soot) and the render pass. ONE copy: the Agent's flow (`AgentShotController`: the menus, D43's stages, the precook at target selection) and a guard's turn (`TurnController._guard_fires`) both call it. The `WeaponBenchController` the old notes below compare it with is gone (they are kept as history). THE SHOOTER is any node with `cell`, `muzzle_points()` ({"pos", "floor"}), `muzzle_origin()` and `play_shot_kick()`: `Agent` and `GuardEnemy`. A row whose shot is a body (`fx.projectile` dart / probes / hook / flare) also needs `fire_projectile()` (the Agent's). A shot makes no noise (the Agent's never has; a shot's noise is GAMEPLAY's).

**Constants / tuning**
- `RubblePresetsRef` = `preload("res://godot/scripts/systems/destruction/rubble_presets.gd")`
- `BlastCalculatorClass` = `preload("res://godot/scripts/systems/destruction/blast_calculator.gd")`
- `FACING_DELTA` = `[ Vector2i(-1, 0),   ## NW Vector2i(0, -1),   ## NE Vector2i(1, 0),    ## SE Vector2i(0, 1),    ## SW ]`
- `PELLET_FLOOD_MAX_STEPS` = `40`
- `MUZZLE_LEVELS_ABOVE_GROUND` = `4`
- `TRACER_FLIGHT_FRAMES` = `8`
- `_TIER_NAME` = `{ Voxel.DamageState.CRACKED: "CRACKED", Voxel.DamageState.DENTED: "DENTED", Voxel.DamageState.DESTROYED: "DESTROYED", }`

**Public vars**
- `var room = null`

**Public API**
- `func salt_for(shooter_tag: String, origin_gu: Vector2i, target_gu: Vector2i) -> String:`
- `func roll_rounds(origin_gu: Vector2i, target_gu: Vector2i, weapon_def, salt: String) -> bool:`
- `func fire(shooter, origin_gu: Vector2i, target_gu: Vector2i, weapon_def, salt: String, tag: String = "AGENT-SHOT", on_resolved: Callable = Callable()) -> void:`
- `func build_plan(origin_gu: Vector2i, target_gu: Vector2i, weapon_def, salt: String) -> Dictionary:`

---

### `turn_controller.gd`

`class_name TurnController` · 501 lines

`godot/scripts/world/controllers/turn_controller.gd`

> TurnController Orchestrates turn phases, enemy AI execution, and alert meter management. Handles tactical state updates, detection/alert accumulation, and camera control.

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `DETECTION_THRESHOLD_SUSPICIOUS` = `0.25`
- `DETECTION_THRESHOLD_ALERT` = `0.50`
- `DETECTION_THRESHOLD_CHASE` = `0.75`
- `ENEMY_CAMERA_TWEEN_DURATION` = `0.4`
- `ENEMY_PHASE_MAX_OPEN_ZOOM` = `2.0`
- `ACTOR_END_HOLD_DELAY` = `0.2`
- `GUARD_AIM_WAIT_S` = `2.0`
- `GUARD_SHOT_HOLD_S` = `0.6`

**Public vars**
- `var room: Node`
- `var turn_manager: TacticalTurnManager = null`
- `var enemy_phase_controller: EnemyPhaseController = null`
- `var agent: Agent = null`
- `var camera: Camera2D = null`
- `var VISUAL_GRID_OFFSET: Vector2 = Vector2.ZERO`
- `var FOW_REVEAL_RADIUS: int = 0`
- `var vision_bonus_tiles: int = 0`
- `var HIP_SHOT_MAX_GU: float = 3.0`

**Public API**
- `func setup( p_turn_manager: TacticalTurnManager, p_enemy_phase_controller: EnemyPhaseController, p_agent: Agent, p_camera: Camera2D, p_fow_controller: Object, p_hud_controller: Object, p_vision_controller: Object, p_guard_coordinator: Object, p_noise_system: Object, p_noise_overlay: Object ) -> void:`
- `func set_constants( p_visual_grid_offset: Vector2, p_fow_radius: int, p_vision_bonus: int, p_alert_max: int, p_alert_gain: int ) -> void:`
- `func set_game_state( p_guards: Array, p_blocked_cells: Dictionary, p_current_blocked_edges: Array[Dictionary], p_room_size: Vector2i ) -> void:`
- `func get_alert_meter() -> int:`
- `func reset_alert_meter() -> void:`
- `func raise_alarm() -> void:`
- `func guards_in_combat() -> bool:`

---

### `wall_press.gd`

extends `RefCounted` · 97 lines

`godot/scripts/world/controllers/wall_press.gd`

> WallPress: the Agent pushes a button on one of its walls (MOVEMENT §11.3's I1). A test in the game: no row of the menu, no AP and nothing the button does yet; the scenario steps `wall_button <n|e|s|w>` and `press` play it. How he moves is worked out by `PressScene` from where the button is. On his knee he pushes one he reaches from it (`AsHeIs`), and gets up for a higher one.

**Constants / tuning**
- `PressSceneRef` = `preload("res://godot/scripts/geometry/press_scene.gd")`
- `AsHeIsRef` = `preload("res://godot/scripts/world/controllers/as_he_is.gd")`
- `WallButtonRef` = `preload("res://godot/scripts/geometry/wall_button3d.gd")`
- `CLIP` = `"press_wall"`
- `HEIGHT_M` = `1.25`
- `GU_M` = `1.6`

---

### `world_markers_overlay_controller.gd`

`class_name WorldMarkersOverlayController` · 164 lines

`godot/scripts/world/controllers/world_markers_overlay_controller.gd`

> WorldMarkersOverlayController Manages shadow spill cosmetics and marker overlays (shadow boundary, light rays). Shadow spill is a cosmetic halo that bleeds from full-shadow tiles onto neighbours. Purely visual — never feeds gameplay (ExposureSystem reads raw geometry).

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `SHADOW_SPILL_RADIUS` = `2`
- `SHADOW_SPILL_MAX_RADIUS` = `4`
- `SHADOW_SPILL_DENSITY_STEP` = `2`
- `SHADOW_SPILL_BASE_DARKEN` = `0.18`
- `SHADOW_SPILL_FALLOFF` = `0.5`
- `SHADOW_SPILL_DIAGONAL_FACTOR` = `0.65`
- `PENUMBRA_MULT` = `0.5`

**Public vars**
- `var room: Node`

**Public API**
- `func setup(tile_shadow: Node2D, lighting_controller: Node, shadow_boundary: Node, light_ray: Node, vision_controller: Node, visual_offset: Vector2, room_size: Vector2i, shadow_tiles: Dictionary) -> void:`
- `func repaint_world_shadows() -> void:`
- `func draw_shadow_debug(canvas: Object = null) -> void:`

---

### `zip_ties.gd`

extends `RefCounted` · 170 lines

`godot/scripts/world/controllers/zip_ties.gd`

> ZipTies: the Agent ties a guard who lies knocked out, so that he does not wake (MOVEMENT §4.2, 2026-12-31; `DESIGN` §10.2). A test in the game: no row of the menu and no AP yet, GAMEPLAY-01 owns them; the scenario step `tie <guard>` plays it. How the two bodies move is worked out by `TieScene` from how he lies, a few milliseconds a frame before it begins; this finds the side of him there is room on and the cell the Agent ends in, and plays the two.

**Constants / tuning**
- `TieSceneRef` = `preload("res://godot/scripts/geometry/tie_scene.gd")`
- `AGENT_CLIP` = `"tie_agent"`
- `LEAVE_CLIP` = `"tie_leave"`
- `GUARD_CLIP` = `"tied_%d"`
- `WALL_CLEAR_GU` = `0.17`
- `WAY_MOST_GU` = `2.6`
- `SLICE_MS` = `4.0`

---

### `cover_query.gd`

extends `RefCounted` · 130 lines

`godot/scripts/world/cover_query.gd`

> CoverQuery: which cover an actor has on each side of the GU he is in (MOVEMENT §11.10 B). Read off what STANDS there now, voxel by voxel, never off the map's word: a wall a blast has holed covers no more, a wall under a window covers up to the sill, a crate and a wall of the same height are the same cover. Pure: `solid` is `func(x, y, level) -> bool`, the voxel of the lattice and its level above the floor that would stop a body or a round (`Room.cover_at` hands it the store and the props). No `class_name`: preload it.

**Constants / tuning**
- `N` = `GeometryCoords.VOXELS_PER_UNIT_AXIS`
- `HALF_LEVELS` = `4`
- `FULL_LEVELS` = `8`
- `SIDEWAYS` = `0.2`
- `SEES_ROUND` = `0.2`
- `STRAIGHT` = `0.05`
- `ACROSS` = `4`

---

### `level_graph.gd`

`class_name LevelGraph` · extends `RefCounted` · 97 lines

`godot/scripts/world/level_graph.gd`

**Constants / tuning**
- `EXIT_CELLS` = `{ "NW": Vector2i(9, 0), "SE": Vector2i(9, 35), "SW": Vector2i(0, 17), "NE": Vector2i(17, 17), }`

**Public API**
- `func generate(seed_input: int) -> Dictionary:`

---

### `playground_map.gd`

`class_name PlaygroundMap` · extends `RefCounted` · 18 lines

`godot/scripts/world/maps/definitions/playground_map.gd`

---

### `procedural_map.gd`

`class_name ProceduralMap` · extends `RefCounted` · 25 lines

`godot/scripts/world/maps/definitions/procedural_map.gd`

---

### `sigma_01_map.gd`

`class_name Sigma01Map` · extends `RefCounted` · 82 lines

`godot/scripts/world/maps/definitions/sigma_01_map.gd`

---

### `file_map_source.gd`

`class_name FileMapSource` · extends `RefCounted` · 221 lines

`godot/scripts/world/maps/file_map_source.gd`

**Constants / tuning**
- `RES_MAPS_DIR` = `"res://maps"`
- `USER_MAPS_DIR` = `"user://maps"`

**Public vars**
- `var registry: Variant`
- `var service: Variant`

**Public API**
- `func list_available() -> Dictionary:`
- `func get_runtime_spec(map_id: String) -> Dictionary:`

---

### `map_catalog.gd`

`class_name MapCatalog` · extends `RefCounted` · 48 lines

`godot/scripts/world/maps/map_catalog.gd`

**Constants / tuning**
- `PlaygroundMapClass` = `preload("res://godot/scripts/world/maps/definitions/playground_map.gd")`
- `Sigma01MapClass` = `preload("res://godot/scripts/world/maps/definitions/sigma_01_map.gd")`
- `ProceduralMapClass` = `preload("res://godot/scripts/world/maps/definitions/procedural_map.gd")`

---

### `map_compass.gd`

`class_name MapCompass` · extends `RefCounted` · 105 lines

`godot/scripts/world/maps/map_compass.gd`

> MapCompass — the compass of a map, DERIVED from its rectangle, never authored (CAPTURE_RAILS_MASTER_PLAN §3.2). `DIRECTION_GLOSSARY` §2-§4, at view N: the rectangle's corners are the compass VERTICES (N top, E right, S bottom, W left) and its sides carry the wall faces' names (NW = the x-min column, NE = the y-min row, SE = the x-max column, SW = the y-max row). These are BASE names: rotation is camera-only (R3D-ROT), so they never change with the view. Everything that names a direction of a map (an exit's side, the safe zone, a rail's framing) asks here; nobody writes `y == 0` again. Works on any `Rect2i` in any one space (the compiled `playable_rect` in raw GU is the usual one), so no buffer arithmetic lives here.

**Constants / tuning**
- `CORNERS` = `["N", "E", "S", "W"]`
- `SIDES` = `["NW", "NE", "SE", "SW"]`
- `OUTWARD` = `{"NW": Vector2i(-1, 0), "NE": Vector2i(0, -1), "SE": Vector2i(1, 0), "SW": Vector2i(0, 1)}`

---

### `map_compiler.gd`

`class_name MapCompiler` · extends `RefCounted` · 728 lines

`godot/scripts/world/maps/map_compiler.gd`

**Constants / tuning**
- `LevelGraphClass` = `preload("res://godot/scripts/world/level_graph.gd")`
- `MapGeometryClass` = `preload("res://godot/scripts/world/maps/map_geometry.gd")`
- `FloorOpeningsRef` = `preload("res://godot/scripts/geometry/floor_openings.gd")`
- `REQUIRED_KEYS` = `["inner_size", "agent_start"]`
- `EXTERIOR_WALL_STOREYS` = `3`
- `DEFAULT_CEILING_FLOORS` = `8`

---

### `map_envelope.gd`

`class_name MapEnvelope` · extends `RefCounted` · 51 lines

`godot/scripts/world/maps/map_envelope.gd`

> MapEnvelope — the segment's measured envelope, read from THE one file `maps/_spec/segment_envelope.json` (CAPTURE_RAILS_MASTER_PLAN §3.3; the same file `gen_segment_map.py` and `segment_budget.py` read). Footprint and buffer are the canon; `reserve` and `compose_storeys` are WARNING thresholds — guides for an author and a future editor, never limits the engine enforces.

**Constants / tuning**
- `PATH` = `"res://maps/_spec/segment_envelope.json"`

---

### `map_geometry.gd`

`class_name MapGeometry` · extends `RefCounted` · 159 lines

`godot/scripts/world/maps/map_geometry.gd`

---

### `map_layout.gd`

`class_name MapLayout` · extends `RefCounted` · 631 lines

`godot/scripts/world/maps/map_layout.gd`

> MapLayout — a map's spatial anchors (CAPTURE_RAILS_MASTER_PLAN §3-§4): the `layout` section's points of interest, regions and objectives, plus everything DERIVED from the rest of the map (bounds, the buffer ring, the compass, the agent's start, the exits, the safe zone) — one object that answers "where is X" for the camera, the overlay, a take and the future scenario editor. COORDINATES. The file speaks INNER GU (rule 7); `MapCompiler` shifts every point and box by the buffer into the compiled `layout` (RAW GU), which is what this object holds. A point is `Vector3(x, y, z)`: `x`, `y` in GU on the 1/8 lattice (cell `i` spans `[i, i+1)`), `z` in STOREYS above the playable ground (relative, never an absolute level: rule 9). `to_world()` is the only conversion to the 3D board (one GU = one world unit, raw x -> world x, raw y -> world z, a storey = one world y unit x `Board3DLive.VERTICAL_SCALE`); `to_section()` goes back to the file through `MapCompiler.raw_to_inner()`, the only inverse. ONE AUTHORITY EACH. The agent's start stays in `actors`, the access points in `legacy_compiler` / `LevelGraph` (read here through the compiled `exit_cells`; the key `layout.exits` is RESERVED until they move, CR-7), the bounds in `board`. LIFECYCLE. Built by `Room.load_map()` from the compiled layout and REPLACED on every load (F2 included); nothing in it changes with a rotation (base coordinates); nothing of it is saved in a checkpoint (static map data — an objective's progress, when the mission system exists, is state keyed by the objective's `id`).

**Constants / tuning**
- `MapCompilerRef` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `MapCompassRef` = `preload("res://godot/scripts/world/maps/map_compass.gd")`
- `MapEnvelopeRef` = `preload("res://godot/scripts/world/maps/map_envelope.gd")`
- `SECTION_KEYS` = `["v", "envelope", "poi", "regions", "objectives"]`
- `RESERVED_KEYS` = `["exits"]`
- `OBJECTIVE_KINDS` = `["reach_terminal", "neutralise", "undetected", "recover_item", "escort", "sabotage", "survive"]`
- `RESERVED_NAMES` = `["map", "map_ring", "agent_start", "agent", "corner_n", "corner_e", "corner_s", "corner_w", "side_nw", "side_ne", "side_se", "side_sw"]`
- `SAFE_ZONE_DEPTH` = `2`
- `MIN_STOREYS` = `1.0`
- `DEFAULT_HOLD` = `60`
- `DEFAULT_MOVE` = `45`
- `KEY_FIELDS` = `["frame", "target", "view", "move", "hold", "ease", "turn", "follow", "centre", "zoom"]`
- `TAKE_FIELDS` = `["id", "profile", "rail", "steps", "at_key", "after_hold", "length", "seed", "note", "env"]`
- `FRAME_MODES` = `["wide", "detail", "close", "fit", "explicit"]`
- `EASES` = `["linear", "in_out", "out"]`
- `TURNS` = `["cut", "orbit"]`
- `VIEWS` = `["N", "E", "S", "W"]`

**Public vars**
- `var playable_rect: Rect2i = Rect2i()`
- `var buffer: int = 0`
- `var map_size: Vector2i = Vector2i.ZERO`
- `var tallest_storeys: float = MIN_STOREYS`
- `var agent_start_cell: Vector2i = Vector2i.ZERO`
- `var exit_cells: Array[Vector2i] = []`
- `var envelope: Dictionary = {}`
- `var poi: Dictionary = {}`
- `var regions: Dictionary = {}`
- `var objectives: Dictionary = {}`
- `var rails: Dictionary = {}`
- `var takes: Dictionary = {}`

**Public API**
- `func load_compiled(compiled: Dictionary) -> RefCounted:`
- `func rail(id: String) -> Dictionary:`
- `func take(id: String) -> Dictionary:`
- `func bounds_box() -> AABB:`
- `func bounds_ring_box() -> AABB:`
- `func exits() -> Array[Dictionary]:`
- `func safe_zone(entry_side: String) -> AABB:`
- `func resolve(ref: String, room: Object = null) -> Dictionary:`
- `func ground_cell(ref: String, room: Object = null) -> Dictionary:`
- `func add_poi(id: String, at_raw: Vector3, tags: Array = []) -> bool:`
- `func add_region(id: String, min_raw: Vector3, max_raw: Vector3, tags: Array = []) -> bool:`
- `func move(id: String, to_or_delta: Vector3) -> bool:`
- `func remove(id: String) -> bool:`
- `func rename(old_id: String, new_id: String) -> bool:`
- `func to_section() -> Dictionary:`

---

### `map_file_service.gd`

`class_name MapFileService` · extends `RefCounted` · 154 lines

`godot/scripts/world/maps/persistence/map_file_service.gd`

> MapFileService — Load/save .map.json files with migration and validation Core responsibilities: 1. Load .map.json from res://maps/ or user://maps/ (user wins on ID collision) 2. Apply per-section migrations (registry delegates the heavy lifting) 3. Deserialize each section via its owner 4. Validate the result before returning 5. Save via serialize + re-emit unknown sections verbatim (tolerant round-trip)

**Constants / tuning**
- `MapLayoutRef` = `preload("res://godot/scripts/world/maps/map_layout.gd")`
- `FORMAT_TAG` = `"infiltraitor-map"`
- `CURRENT_SCHEMA_VERSION` = `3`

**Public vars**
- `var MapSectionRegistryClass = preload("res://godot/scripts/world/maps/persistence/map_section_registry.gd")`
- `var registry: Variant`

**Public API**
- `func load_file(path: String) -> Dictionary:`
- `func save_file(path: String, spec: Dictionary) -> Dictionary:`

---

### `map_section_registry.gd`

`class_name MapSectionRegistry` · extends `RefCounted` · 65 lines

`godot/scripts/world/maps/persistence/map_section_registry.gd`

> MapSectionRegistry — Anti-breakage core for tolerant round-trip serialization A section owner encapsulates everything the engine knows about a given section's internal shape: serialization, deserialization, and the migration chain from prior versions. The registry is the ONLY code that special-cases sections by name; the core load/save loop (MapFileService) is generic and never touches section internals. Adding a new section = one registration; adding a field to an existing section = one migration lambda. This mechanism satisfies requirement 4: "hard to break; keeps saving correctly after new sections are invented."

**Public API**
- `func register(owner: SectionOwner) -> void:`
- `func get_owner(section_id: String) -> SectionOwner:`
- `func known_sections() -> Array:`
- `func migrate_section(section_id: String, raw: Dictionary) -> Variant:`

---

### `map_sections_v1.gd`

`class_name MapSectionsV1` · extends `RefCounted` · 443 lines

`godot/scripts/world/maps/persistence/map_sections_v1.gd`

> MapSectionsV1 — Registration of board, walls, blocks, props, actors sections (v1)

---

### `roof_sheet_release.gd`

`class_name RoofSheetRelease` · extends `RefCounted` · 449 lines

`godot/scripts/world/roof_sheet_release.gd`

> RoofSheetRelease — what a soft roof IS, to be let go: its voxels, what holds it, the walls it can hang against, and the sheet it becomes. ROOF_MASTER_PLAN v0.28. Pure reads of the room's state (the slab registry, the voxel store, the layout); nothing is written here. `Room.release_roof_sheet()` does the writing: it destroys the voxels this collects, flushes the board and starts the `SoftSheet3D` this describes. The supports are the SAME rule as `DetonationPlanBuilder._roof_islands` (a roof voxel is HELD when a standing voxel that is not part of the roof touches it on one of six faces): a roof resting on a wall's top, against a block, under another roof. Those columns become the sheet's pinned nodes; with none, the whole roof falls.

**Constants / tuning**
- `NEIGHBOURS` = `[Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]`

---

### `room.gd`

extends `Node2D` · 10658 lines

`godot/scripts/world/room.gd`

**Signals**
- `signal blast_beat(beat: String)`

**Constants / tuning**
- `GroundGridRef` = `preload("res://godot/scripts/geometry/ground_grid.gd")`
- `AgentCoverRef` = `preload("res://godot/scripts/world/controllers/agent_cover_controller.gd")`
- `AgentMenuRef` = `preload("res://godot/scripts/world/controllers/agent_menu_controller.gd")`
- `CoverQueryRef` = `preload("res://godot/scripts/world/cover_query.gd")`
- `VoxelWeaknessRef` = `preload("res://godot/scripts/systems/destruction/voxel_weakness.gd")`
- `ScenarioDrawRef` = `preload("res://godot/scripts/systems/scenario_draw.gd")`
- `MapCatalogClass` = `preload("res://godot/scripts/world/maps/map_catalog.gd")`
- `LiquidRegistryRef` = `preload("res://godot/scripts/systems/liquid_registry.gd")`
- `LiquidSheet3DRef` = `preload("res://godot/scripts/geometry/liquid_sheet3d.gd")`
- `LiquidFalls3DRef` = `preload("res://godot/scripts/geometry/liquid_falls3d.gd")`
- `LiquidFieldRef` = `preload("res://godot/scripts/systems/liquid_field.gd")`
- `LiquidExposureRef` = `preload("res://godot/scripts/systems/liquid_exposure.gd")`
- `FootprintMarks3DRef` = `preload("res://godot/scripts/geometry/footprint_marks3d.gd")`
- `LiquidFlameTonguesRef` = `preload("res://godot/scripts/geometry/liquid_flame_tongues.gd")`
- `LiquidFlamesRef` = `preload("res://godot/scripts/geometry/liquid_flames.gd")`
- `MaterialRowsRef` = `preload("res://godot/scripts/systems/material_rows.gd")`
- `LiquidFireLightsRef` = `preload("res://godot/scripts/systems/liquid_fire_lights.gd")`
- `LiquidFireRef` = `preload("res://godot/scripts/systems/liquid_fire.gd")`
- `FluidPlaneRef` = `preload("res://godot/scripts/systems/fluid_plane.gd")`
- `LiquidRulesControllerRef` = `preload("res://godot/scripts/world/controllers/liquid_rules_controller.gd")`
- `LiquidAgentStatusRef` = `preload("res://godot/scripts/systems/liquid_agent_status.gd")`
- `FluidContainerRef` = `preload("res://godot/scripts/systems/fluid_container.gd")`
- `GroundDecals3DRef` = `preload("res://godot/scripts/geometry/ground_decals3d.gd")`
- `SurfaceRulesRef` = `preload("res://godot/scripts/systems/surface_rules.gd")`
- `VentEmitterRef` = `preload("res://godot/scripts/overlays/vent_emitter.gd")`
- `GroundScatterRef` = `preload("res://godot/scripts/geometry/ground_scatter.gd")`
- `GroundTransitions3DRef` = `preload("res://godot/scripts/geometry/ground_transitions3d.gd")`
- `GlassShardShapes` = `preload("res://godot/scripts/systems/destruction/glass_shard_shapes.gd")`
- `GlassRainOverlay` = `preload("res://godot/scripts/overlays/glass_rain_overlay.gd")`
- `MapCompilerClass` = `preload("res://godot/scripts/world/maps/map_compiler.gd")`
- `MapLayoutClass` = `preload("res://godot/scripts/world/maps/map_layout.gd")`
- `CaptureControllerClass` = `preload("res://godot/scripts/world/controllers/capture_controller.gd")`
- `FloatingCollectibleClass` = `preload("res://godot/scripts/overlays/floating_collectible.gd")`
- `ScenarioStepsClass` = `preload("res://godot/scripts/world/controllers/scenario_steps.gd")`
- `LayoutOverlay3DClass` = `preload("res://godot/scripts/overlays/layout_overlay3d.gd")`
- `LevelGraphClass` = `preload("res://godot/scripts/world/level_graph.gd")`
- `GuardEnemyClass` = `preload("res://godot/scripts/agents/guard_enemy.gd")`
- `CeilingPropOverlayClass` = `preload("res://godot/scripts/overlays/ceiling_prop_overlay.gd")`
- `TileOverlayClass` = `preload("res://godot/scripts/overlays/tile_overlay.gd")`
- `DebugToolsControllerClass` = `preload("res://godot/scripts/world/controllers/debug_tools_controller.gd")`
- `InputControllerClass` = `preload("res://godot/scripts/world/controllers/input_controller.gd")`
- `PerspectiveMapperClass` = `preload("res://godot/scripts/world/utilities/perspective_mapper.gd")`
- `GlassOpening` = `preload("res://godot/scripts/systems/destruction/glass_opening.gd")`
- `SelectionControllerClass` = `preload("res://godot/scripts/world/controllers/selection_controller.gd")`
- `GrenadeControllerClass` = `preload("res://godot/scripts/world/controllers/grenade_controller.gd")`
- `AgentShotControllerClass` = `preload("res://godot/scripts/world/controllers/agent_shot_controller.gd")`
- `ShotResolverClass` = `preload("res://godot/scripts/world/controllers/shot_resolver.gd")`
- `DetonateContextMenuClass` = `preload("res://godot/scripts/ui/detonate_context_menu.gd")`
- `ModalStackClass` = `preload("res://godot/scripts/ui/modal_stack.gd")`
- `WorldMarkersOverlayControllerClass` = `preload("res://godot/scripts/world/controllers/world_markers_overlay_controller.gd")`
- `RoomBuilderClass` = `preload("res://godot/scripts/world/builders/room_builder.gd")`
- `TurnControllerClass` = `preload("res://godot/scripts/world/controllers/turn_controller.gd")`
- `ShadowBoundaryOverlayClass` = `preload("res://godot/scripts/overlays/shadow_boundary_overlay.gd")`
- `LightRayOverlayClass` = `preload("res://godot/scripts/overlays/light_ray_overlay.gd")`
- `ShrapnelOverlayClass` = `preload("res://godot/scripts/overlays/shrapnel_overlay.gd")`
- `AimBubbleOverlayClass` = `preload("res://godot/scripts/overlays/aim_bubble_overlay.gd")`
- `ThrowPerimeterOverlayClass` = `preload("res://godot/scripts/overlays/throw_perimeter_overlay.gd")`
- `ThrowArcOverlayClass` = `preload("res://godot/scripts/overlays/throw_arc_overlay.gd")`
- `ViewContextClass` = `preload("res://godot/scripts/systems/view_context.gd")`
- `ScenarioRunnerClass` = `preload("res://godot/scripts/systems/scenario_runner.gd")`
- `Board3DLiveClass` = `preload("res://godot/scripts/geometry/board3d_live.gd")`
- `ActorMesh3DClass` = `preload("res://godot/scripts/geometry/actor_mesh3d.gd")`
- `VisionCone3DClass` = `preload("res://godot/scripts/geometry/vision_cone3d.gd")`
- `BoardProbeClass` = `preload("res://godot/scripts/systems/board_probe.gd")`
- `WorldRenderScaleClass` = `preload("res://godot/scripts/systems/world_render_scale.gd")`
- `TargetCursorOverlayClass` = `preload("res://godot/scripts/overlays/target_cursor_overlay.gd")`
- `EmberOverlayClass` = `preload("res://godot/scripts/overlays/ember_overlay.gd")`
- `SmokeSparkOverlayClass` = `preload("res://godot/scripts/overlays/smoke_spark_overlay.gd")`
- `DebrisOverlayClass` = `preload("res://godot/scripts/overlays/debris_overlay.gd")`
- `ExplosionFlashOverlayClass` = `preload("res://godot/scripts/overlays/explosion_flash_overlay.gd")`
- `VisionControllerClass` = `preload("res://godot/scripts/controllers/vision_controller.gd")`
- `HudControllerClass` = `preload("res://godot/scripts/controllers/hud_controller.gd")`
- `LightingControllerClass` = `preload("res://godot/scripts/controllers/lighting_controller.gd")`
- `CameraControllerClass` = `preload("res://godot/scripts/controllers/camera_controller.gd")`
- `FowControllerClass` = `preload("res://godot/scripts/controllers/fow_controller.gd")`
- `GuardCoordinatorClass` = `preload("res://godot/scripts/controllers/guard_coordinator.gd")`
- `DevVisionStatusPanelClass` = `preload("res://godot/scripts/debug/dev_vision_status_panel.gd")`
- `GuGridOverlayClass` = `preload("res://godot/scripts/overlays/gu_grid_overlay.gd")`
- `BlastWireframeOverlayClass` = `preload("res://godot/scripts/overlays/blast_wireframe_overlay.gd")`
- `VoxelBoardClass` = `preload("res://godot/scripts/geometry/voxel_board.gd")`
- `OcclusionSetClass` = `preload("res://godot/scripts/systems/occlusion_set.gd")`
- `OcclusionOverlayClass` = `preload("res://godot/scripts/overlays/occlusion_overlay.gd")`
- `INVALID_CELL` = `Vector2i(-9999, -9999)`
- `VISUAL_GRID_OFFSET` = `Vector2(0.0, 512.0)`
- `WALL_BASE_Z_INDEX` = `10`
- `WALL_FLOOR_STEP_PX` = `GeometryCoords.VOXEL_STOREY_HEIGHT_PX`
- `LIQUID_FOOTPRINT_STEPS` = `8`
- `LIQUID_FOOTPRINT_FADE` = `0.88`
- `FIRE_LIGHT_BUDGET_US` = `5000`
- `FIRE_LIGHT_UPLOAD_S` = `0.5`
- `GROUND_SCATTER_LAYER_BUDGET` = `1.5`
- `CLAIM_TAG_UNKNOWN` = `0`
- `CLAIM_TAG_COLUMN` = `1`
- `CLAIM_TAG_SLAB` = `2`
- `CLAIM_TAG_SLICE_BASE` = `10`
- `RAIN_STEP_FLIGHTS` = `32`
- `GLASS_COLLAPSE_INDEX_BUDGET_US` = `12000`
- `GlassSupportRef` = `preload("res://godot/scripts/systems/destruction/glass_support.gd")`
- `ShotProjectilesRef` = `preload("res://godot/scripts/geometry/shot_projectiles3d.gd")`
- `GlassVoxelFall3DClass` = `preload("res://godot/scripts/geometry/glass_voxel_fall3d.gd")`
- `SHADOW_MULT` = `GuardEnemy.SHADOW_MULT`
- `PENUMBRA_MULT` = `GuardEnemy.PENUMBRA_MULT`
- `VISION_TILE_RADIUS` = `5`
- `FOW_REVEAL_RADIUS` = `9`
- `WORLD_TILE_PX` = `128.0`
- `ENEMY_CAMERA_TWEEN_DURATION` = `0.45`
- `ENEMY_PHASE_MAX_OPEN_ZOOM` = `0.65`
- `ACTOR_END_HOLD_DELAY` = `0.5`
- `TRAIL_MAX` = `5`
- `AIM_Z_FOOTPRINT` = `100`
- `AIM_Z_PERIMETER` = `101`
- `AIM_Z_DOME` = `102`
- `AIM_Z_ARC` = `104`
- `PROP_DEBRIS_FAR_EVERY` = `5`
- `DEBRIS_SOOT_MULT` = `[0.10, 0.35, 0.60, 0.85]`
- `DEBRIS_TINT_SCALE` = `{"wood": 0.72}`
- `BLAST_ISO_GROUND_SQUASH` = `0.5`
- `GUARD_NOISE_CHANCE_BY_STATE` = `{ "patrol": 0.15, "suspicious": 0.40, "alert": 0.60, "chase": 0.70, "search": 0.50, }`
- `GUARD_NOISE_INTENSITY_BY_STATE` = `{ "patrol": 0.4, "suspicious": 0.6, "alert": 0.9, "chase": 1.0, "search": 0.7, }`
- `WHISTLE_RADIUS` = `3`
- `FRAMING_PORTRAIT_CANVAS` = `Vector2i(390, 844)`
- `FRAMING_LANDSCAPE_CANVAS` = `Vector2i(844, 390)`
- `FRAMING_DESKTOP_CANVAS` = `Vector2i(1280, 720)`
- `SKYLIGHT_HIT_RADIUS` = `6.5`
- `LIGHT_APPLY_SLICE_US` = `10000`
- `NO_SHOOTER` = `Vector2i(-99999, -99999)`
- `RubblePresetsRef` = `preload("res://godot/scripts/systems/destruction/rubble_presets.gd")`
- `SPLINTER_STAMP_CHANCE` = `70`
- `CellPlaneStoreClass` = `preload("res://godot/scripts/systems/cell_plane_store.gd")`
- `ShardField3DWarmRef` = `preload("res://godot/scripts/geometry/shard_field3d.gd")`
- `SHOT_REPAINT_SOOT_RINGS` = `3`
- `SHOT_PRECOOK_WARM_BUDGET_US` = `6000`
- `PERF_SNAPSHOT_MISSING` = `Vector2i(-1, -1)`
- `GroundCanvas3DRoomRef` = `preload("res://godot/scripts/geometry/ground_canvas3d.gd")`
- `VIEW_CHECK_EVERY_FRAMES` = `10`
- `VIEW_SETTLE_USEC` = `250_000`
- `TEST_ZONE_GRENADE_GUS` = `[ Vector2i(3, 5),   ## concrete wall (gu 2,2 - 4,2) Vector2i(8, 5),   ## metal wall (gu 7,2 - 9,2) Vector2i(13, 5),  ## stone wall (gu 12,2 - 14,2) Vector2i(18, 5),  ## wood wall (gu 17,2 - 19,2) ]`
- `OVERLAY_TARGET_KEYS` = `["_ground", "_tiles_ground", "_world", "_field3d", "_glow_field3d", "_trail_field3d", "_dust_field3d", "_chip_field3d", "_puff_field3d", "_spark_field3d"]`
- `DRESS_PICTURE` = `"res://ASSETS/cards/coat_in_pack_%s"`
- `DRESS_CARDS` = `{ TripoFigure.OWN_DRESS: {"title": "ui.card.uniform.title", "lines": ["ui.card.uniform.coat", "ui.card.uniform.walk"]}, "black": {"title": "ui.card.stealth.title", "lines": ["ui.card.stealth.coat", "ui.card.stealth.walk"]}, }`
- `CARD_GLIDE_S` = `0.35`

**@export**
- `segment_grid_pos: Vector2i = Vector2i(1, 1)`
- `level_seed: int = 0`
- `map_id: String = "PLAYGROUND"`

**Public vars**
- `var map_layout: RefCounted = null`
- `var agent_cover: AgentCoverRef = null`
- `var agent_menu: AgentMenuRef = null`
- `var vision_bonus_tiles: int = 0`
- `var vfx_dust_chance: float = 0.4`
- `var vfx_spark_chance: float = 0.65`
- `var vfx_chip_chance: float = 0.55`
- `var vfx_dust_materials: Array[String] = ["concrete", "stone", "gravel", "earth"]`
- `var vfx_metal_spark_count_min: int = 3`
- `var vfx_metal_spark_count_max: int = 8`
- `var vfx_stone_spark_count: int = 2`
- `var vfx_chip_count_min: int = 1`
- `var vfx_chip_count_max: int = 4`
- `var vfx_debris_pile_min_pieces: int = 2`
- `var vfx_debris_pile_max_pieces: int = 5`
- `var vfx_debris_pile_spread: float = 0.35`
- `var vfx_prop_debris_scatter: float = 0.45`
- `var vfx_smoke_darken_wood: float = 0.55`
- `var vfx_smoke_darken_default: float = 0.15`
- `var vfx_smoke_alpha: float = 0.6`
- `var vfx_metal_spark_color: Color = Color(1.0, 0.95, 0.7, 1.0)`
- `var vfx_stone_spark_color: Color = Color(0.9, 0.6, 0.35, 0.9)`
- `var vfx_impact_profiles: Dictionary = { "metal":    {"sparks": 16, "smoke": false, "dust": false, "chips": 0}, "stone":    {"sparks": 7,  "smoke": false, "dust": true,  "dust_chance": 0.35, "chips": 0},   ## Director 2026-10-13: a little more than one in four, less than the others "concrete": {"sparks": 2,  "smoke": true,  "dust": true,  "chips": 0}, ## Brick follows stone, a little more fragile (Director 2026-10-05): fewer sparks. "brick":    {"sparks": 5,  "smoke": false, "dust": true,  "chips": 0}, ## Plywood (madeirite): wood with more splinters (Director 2026-10-12). "plywood":  {"sparks": 0,  "smoke": true,  "dust": false, "chips": 6, "chip_spread": 2.0, "chip_stamp": 0.55}, ## Cardboard and fabric (Director 2026-10-12): no splinters, no dust; a darker smoke fills the opening to pull the eye (`smoke_dark`). "cardboard": {"sparks": 0, "smoke": true,  "dust": false, "chips": 0, "smoke_dark": 0.55}, "fabric":   {"sparks": 0,  "smoke": true,  "dust": false, "chips": 0, "smoke_dark": 0.6}, "wood":     {"sparks": 0,  "smoke": true,  "dust": false, "chips": 3, "chip_spread": 1.8, "chip_stamp": 0.4},   ## Director 2026-10-12: chips fan out farther and fade; where they land a debris stamp stays }`
- `var vfx_impact_spark_jitter: float = 0.35`
- `var vfx_impact_dust_chance: float = 0.5`
- `var vfx_impact_face_offset_gu: float = 0.03`
- `var vfx_impact_spray_cone_deg: float = 38.0`
- `var vfx_surface_spark_speed_scale: float = 2.2`
- `var vfx_surface_spark_duration_scale: float = 0.6`
- `var blast_debris_rate_scale: float = 0.25`
- `var blast_burst_ember_count: int = 22`
- `var blast_burst_ember_spread_px: float = 64.0`
- `var blast_burst_ember_life_min: float = 0.50`
- `var blast_burst_ember_life_max: float = 1.25`
- `var blast_burst_ember_start_radius_px: float = 7.0`
- `var blast_burst_ember_speed_min: float = 150.0`
- `var blast_burst_ember_speed_max: float = 320.0`
- `var blast_burst_ember_drag: float = 3.4`
- `var blast_burst_ember_rise_px_s: float = 150.0`
- `var blast_burst_ember_rise_jitter: float = 0.45`
- `var blast_burst_ember_up_deg: float = 72.0`
- `var blast_burst_ember_down_deg: float = 10.0`
- `var blast_burst_spark_count: int = 34`
- `var blast_burst_spark_color: Color = Color(1.0, 0.9, 0.62, 1.0)`
- `var blast_burst_dust_count: int = 7`
- `var blast_burst_dust_drop_px: float = 44.0`
- `var blast_burst_height_gu: float = 0.25`
- `var blast_burst_dust_color: Color = Color(0.62, 0.58, 0.52, 1.0)`
- `var render_scale_m: float = 1.0`
- `var soft_roofs_rest: bool = false`
- `var soft_sheet_voxels: Dictionary = {}`
- `var soft_walls_rest: bool = false`
- `var SHADOW_SPILL_MAX_RADIUS: int = 4`
- `var SHADOW_SPILL_DENSITY_STEP: int = 2`
- `var SHADOW_SPILL_BASE_DARKEN: float = 0.18`
- `var SHADOW_SPILL_FALLOFF: float = 0.5`
- `var SHADOW_SPILL_DIAGONAL_FACTOR: float = 0.65`
- `var fuse_ember_rate: Vector2 = Vector2(9.0, 80.0)`
- `var fuse_ember_radius_scale: Vector2 = Vector2(0.30, 0.52)`
- `var fuse_spark_burst_rate: Vector2 = Vector2(1.5, 10.0)`
- `var fuse_sputter_life_min: float = 0.14`
- `var fuse_sputter_life_max: float = 0.32`
- `var fuse_sputter_jitter_px: float = 3.5`
- `var fuse_sputter_rise_px_s: float = 36.0`
- `var fuse_max_dt: float = 0.1`
- `var fuse_smoke_rate: Vector2 = Vector2(1.6, 5.0)`
- `var fuse_smoke_color: Color = Color(0.88, 0.87, 0.84, 0.30)`
- `var fuse_smoke_scale: float = 0.30`
- `var fuse_smoke_duration_scale: float = 0.55`
- `var fuse_smoke_drift_scale: float = 0.30`
- `var muzzle_flash_count: int = 8`
- `var muzzle_flash_life: float = 0.30`
- `var muzzle_flash_spread_px: float = 7.0`
- `var muzzle_flash_forward_px: float = 9.0`
- `var muzzle_spark_count: int = 14`
- `var muzzle_spark_cone_deg: float = 26.0`
- `var muzzle_spark_color: Color = Color(1.0, 0.93, 0.66, 1.0)`
- `var muzzle_smoke_color: Color = Color(0.88, 0.87, 0.84, 0.34)`
- `var muzzle_smoke_scale: float = 0.7`
- `var muzzle_smoke_puffs: int = 2`
- `var muzzle_smoke_forward_px: float = 22.0`
- `var muzzle_smoke_duration_scale: float = 0.35`
- `var muzzle_smoke_drift_scale: float = 0.22`
- `var muzzle_smoke_delay_factor: float = 1.0`
- `var muzzle_flash_radius_scale: float = 2.0`
- `var muzzle_floor_drop_px: float = 96.0`
- `var energy_spark_count: int = 10`
- `var prop_collapse_standing_fraction: float = 0.2`
- `var PROP_DEBRIS_RAIN_BATCH: int = 24`
- `var weapon_soot_radius: int = 3`
- `var consequence_beat: bool = DevFlag.value("CONSEQUENCE", "") != "0"`
- `var consequence_light_seconds: float = ( DevFlag.value("LIGHT_SECONDS", "").to_float() if DevFlag.value("LIGHT_SECONDS", "").is_valid_float() else 1.0)`
- `var consequence_light_steps: int = 12`

**Public API**
- `func bump_world_revision() -> void:`
- `func record_voxel_damage_to_base(grid_pos: Vector2i, level: int, damage_state: int, is_blast: bool = false, carved_side: int = Voxel.CarvedSide.NONE, variant: int = 0, substrate: int = 0, source: Voxel = null) -> void:`
- `func record_claim_damage_to_base(v: Voxel) -> void:`
- `func record_glass_crack_to_base(hit_grid_pos: Vector2i, hit_level: int, wide: bool) -> void:`
- `func claim_glass_opening_for_hit(grid_pos: Vector2i, level: int, wide: bool, record: bool = true) -> String:`
- `func claim_glass_craze(grid_pos: Vector2i, level: int, intensity: float, record: bool = true) -> int:`
- `func prefetch_glass_crazes(crazes: Array) -> void:`
- `func record_glass_shards(piles: Dictionary) -> int:`
- `func spawn_glass_rain(flights: Array, with_dust: bool = true, tint: Variant = null, paused: bool = false) -> int:`
- `func begin_glass_rain(flights: Array, with_dust: bool = true, tint: Variant = null, paused: bool = false) -> Dictionary:`
- `func step_glass_rain(job: Dictionary, budget_usec: int) -> bool:`
- `func spawn_skylight_burst(bursts: Array) -> void:`
- `func claim_glass_remnants(remnants: Array, record: bool = true) -> int:`
- `func claim_glass_rim_shards(shards: Array, record: bool = true) -> int:`
- `func reap_orphaned_remnants() -> Dictionary:`
- `func schedule_glass_collapse(delay_s: float) -> void:`
- `func start_glass_collapse(plan: Array) -> void:`
- `func glass_opening_for(grid_pos: Vector2i, level: int, wide: bool) -> String:`
- `func glass_base_key(grid_pos: Vector2i, level: int) -> String:`
- `func load_map(new_map_id: String, new_seed: int = 0) -> void:`
- `func view_direction() -> String:`
- `func set_agent_acting(on: bool) -> void:`
- `func is_agent_acting() -> bool:`
- `func set_framing(framing: String, via: String = "code") -> void:`
- `func board3d() -> Node:`
- `func toggle_layout_overlay(rail_id: String = "") -> void:`
- `func scenario_steps() -> Node:`
- `func capture() -> Node:`
- `func set_capture_view(ground_centre: Vector2, zoom: float) -> void:`
- `func material_tints() -> Dictionary:`
- `func schedule_structural_support(touched: Array) -> void:`
- `func cloths_for_save() -> Array:`
- `func refresh_cloth_records() -> void:`
- `func rebuild_soft_sheets() -> void:`
- `func scorch_soft_sheets(epicentre: Vector2) -> void:`
- `func soft_roof_supports() -> Dictionary:`
- `func release_soft_roofs_after_blast(before: Dictionary) -> bool:`
- `func release_roof_sheet(roof: Dictionary, from_rest: bool = true, blast_cells: Dictionary = {}) -> bool:`
- `func set_camera_zoom(zoom_level: float, via: String = "code") -> void:`
- `func guard_cell(index: int) -> Variant:`
- `func centre_camera_on(target: Variant) -> void:`
- `func leaning_walls(cells: Array[Vector2i]) -> Dictionary:`
- `func cover_at(cell: Vector2i) -> Dictionary:`
- `func cover_reader() -> Callable:`
- `func cell_occupied_by_other(cell: Vector2i, who: Node) -> bool:`
- `func opened_edge_keys_full() -> Dictionary:`
- `func spawn_blast_burst(world_pos: Vector2, ground_2d: Vector2 = ParticleMath.NO_FLOOR) -> void:`
- `func tick_fuse_fx(key: int, pos_2d: Vector2, floor_2d: Vector2, anchor_3d: Vector3, intensity: float, dt: float) -> void:`
- `func end_fuse_fx(key: int) -> void:`
- `func spawn_muzzle_flash(muzzle_pos: Vector2, direction: Vector2, muzzle_floor: Vector2 = Vector2.INF) -> void:`
- `func spawn_energy_flash(muzzle_pos: Vector2, direction: Vector2, color: Color, muzzle_floor: Vector2 = Vector2.INF) -> void:`
- `func dispatch_impact_vfx(grid_pos: Vector2i, level: int, material_id: String, carved_side: int = Voxel.CarvedSide.NONE, shooter_gu: Vector2i = NO_SHOOTER, dust_chance: float = -1.0, chips_mult: float = 1.0) -> void:`
- `func spawn_prop_shatter(cell: Vector2i, level: int, material_id: String, fragment_count: int = 8) -> void:`
- `func prop_top_px(gu: Vector2i) -> float:`
- `func apply_prop_proximity_effects(gu_rings: Dictionary, bomb_def) -> void:`
- `func release_prop_breaks() -> void:`
- `func spawn_shot_rubble(cells: Array, push_dir: Vector3, seed: String, forward: bool = false) -> int:`
- `func spawn_blast_rubble(cells: Array, epicentre: Vector2) -> int:`
- `func spawn_blast_breaches(cells: Array) -> int:`
- `func spawn_blast_roof_rubble(cells: Array, epicentre: Vector2) -> int:`
- `func char_after_fire(cells: Array) -> void:`
- `func season_blast_trickles(trickles: Array) -> void:`
- `func season_blast_impacts(impacts: Array, source_gu: Vector2i) -> void:`
- `func apply_prop_debris_fall(touched_voxels: Array, source_gu: Vector2i, gu_rings: Dictionary, bomb_def) -> void:`
- `func begin_prop_debris_fall(touched_voxels: Array, source_gu: Vector2i, gu_rings: Dictionary, bomb_def) -> Dictionary:`
- `func step_prop_debris_fall(job: Dictionary, budget_usec: int) -> bool:`
- `func blast_smoke_tints() -> Dictionary:`
- `func blast_debris_policy() -> Dictionary:`
- `func blast_debris_palette() -> Dictionary:`
- `func begin_shot_precook(predict_destroyed: Dictionary, scope_gus: Array) -> void:`
- `func cancel_shot_precook() -> void:`
- `func shot_precook_ready() -> void:`
- `func shot_repaint_scope(impact_gus: Array) -> Array:`
- `func stamp_soot(writes: Dictionary) -> Dictionary:`
- `func absorb_scorch(writes: Dictionary) -> void:`
- `func settle_soot() -> Dictionary:`
- `func project_soot_store() -> void:`
- `func apply_shot_soot(touched: Array, radius: int = -1) -> void:`
- `func ground_size() -> Vector2i:`
- `func has_ground_cell(cell: Vector2i) -> bool:`
- `func screen_of_lifted(point_2d: Vector2, floor_2d: Vector2) -> Vector2:`
- `func liquid_stand_y(cell: Vector2i, actor: Node) -> float:`
- `func refresh_liquid_containers(voxels: Array) -> void:`
- `func register_body_lights(fire_lights: RefCounted) -> void:`
- `func queue_light_cells(gus: Array) -> void:`
- `func ignite_liquids(centre: Vector2, radius: float) -> int:`
- `func liquid_fire_at(cell: Vector2i):`
- `func field_lights(registry) -> Array:`
- `func liquid_at(cell: Vector2i) -> Dictionary:`
- `func tick_liquids() -> void:`
- `func view_context() -> Dictionary:`
- `func event_probe_arm(beat: String) -> void:`
- `func event_probe_beat(beat: String) -> void:`
- `func event_probe_report(label: String) -> void:`
- `func report_blast_passage(delta) -> void:`
- `func report_passage_of(voxels: Array, tag: String) -> void:`
- `func play_consequence_light(delta = null) -> void:`
- `func begin_blast_lock() -> void:`
- `func end_blast_lock() -> void:`
- `func is_resolving_action() -> bool:`
- `func is_grenade_targeting() -> bool:`

---

### `tile_semantics.gd`

`class_name TileSemantics` · extends `RefCounted` · 152 lines

`godot/scripts/world/tile_semantics.gd`

> TileSemantics — Semantic metadata for worldbuilding Centralizes height classes, structural meaning, stealth modifiers, and flags. Decouples tile behavior from visual representation. This is the source of truth for tile meaning in the lighting system.

**Constants / tuning**
- `HEIGHT_FLOOR` = `0`
- `HEIGHT_LOW_COVER` = `1`
- `HEIGHT_HUMAN` = `2`
- `HEIGHT_TALL_STRUCTURE` = `3`
- `HEIGHT_OVERHEAD` = `4`
- `STRUCT_FLOOR` = `"floor"`
- `STRUCT_LOW_COVER` = `"low_cover"`
- `STRUCT_WALL` = `"wall"`
- `STRUCT_TALL` = `"tall"`
- `STRUCT_OVERHEAD` = `"overhead"`
- `LAYER_SUBFLOOR` = `0`
- `LAYER_PLAYABLE` = `1`
- `LAYER_STRUCTURAL` = `2`
- `LAYER_OVERHEAD` = `3`
- `HEIGHT_NAMES` = `{ HEIGHT_FLOOR: "FLOOR", HEIGHT_LOW_COVER: "LOW_COVER", HEIGHT_HUMAN: "HUMAN", HEIGHT_TALL_STRUCTURE: "TALL", HEIGHT_OVERHEAD: "OVERHEAD", }`
- `STRUCT_NAMES` = `{ STRUCT_FLOOR: "Floor", STRUCT_LOW_COVER: "LowCover", STRUCT_WALL: "Wall", STRUCT_TALL: "Tall", STRUCT_OVERHEAD: "Overhead", }`
- `LAYER_NAMES` = `{ LAYER_SUBFLOOR: "L0-Subfloor", LAYER_PLAYABLE: "L1-Playable", LAYER_STRUCTURAL: "L2-Structural", LAYER_OVERHEAD: "L3-Overhead", }`

**Public vars**
- `var height_class: int = HEIGHT_FLOOR`
- `var structural_type: String = STRUCT_FLOOR`
- `var layer_assignment: int = LAYER_PLAYABLE`
- `var receives_shadow: bool = true`
- `var receives_light: bool = true`
- `var blocks_los: bool = false`
- `var blocks_light: bool = false`
- `var is_light_anchor: bool = false`
- `var anchor_type: String = ""`
- `var has_hazard: bool = false`
- `var hazard_type: String = ""`

**Public API**
- `func debug_info() -> String:`

---

### `iso_projection.gd`

`class_name IsoProjection` · 134 lines

`godot/scripts/world/utilities/iso_projection.gd`

**Constants / tuning**
- `AXIS_X` = `Vector2(128.0, 64.0)`
- `AXIS_Y` = `Vector2(-128.0, 64.0)`
- `AXIS_Z` = `Vector2(0.0, -GeometryCoords.VOXEL_STOREY_HEIGHT_PX)`

---

### `perspective_mapper.gd`

`class_name PerspectiveMapper` · 74 lines

`godot/scripts/world/utilities/perspective_mapper.gd`

> Perspective Mapper: static utility for the four compass views' cell maps (base N <-> view). Extracted from room.gd (Task 04 modularization). 2026-11-11 (HERITAGE T1): the layout rotation (`layout_with_perspective`, the tile-name and face remaps, `rotated_size`, the light-angle delta) went: rotation is camera-only since R3D-ROT and the game never rotates a layout. What is left are the cell maps the blast and the occlusion still use.

**Constants / tuning**
- `DIRECTIONS` = `["N", "E", "S", "W"]`

---

### `wall_edge_data.gd`

`class_name WallEdgeData` · 30 lines

`godot/scripts/world/wall_edge_data.gd`

> Consolidated edge key generation and wall blocking logic. Centralizes edge handling to prevent duplication and enable consistent future enhancements.

---
