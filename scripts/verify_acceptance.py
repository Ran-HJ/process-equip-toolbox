#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""验算 docs/PRD.md 第6节验收用例的标准答案（开发验收时对照用）。

用法: python scripts/verify_acceptance.py
输出即为 App 各模块开发完成后应显示的数字。
"""
import math

# GB/T 709 常用钢板标准厚度序列（mm）
STD_PLATE = [6, 8, 10, 12, 14, 16, 18, 20, 22, 25, 28, 30, 32, 36, 40, 45, 50, 55, 60]


def round_up_plate(thickness_mm: float):
    """设计厚度向上圆整到标准钢板厚度；超出序列返回 None。"""
    for t in STD_PLATE:
        if t >= thickness_mm:
            return t
    return None


def wall_thickness(p, Di, sigma_t, phi, C2, dn=None):
    """GB150 内压圆筒：δ = p·Di / (2[σ]t·φ − p)"""
    delta = p * Di / (2 * sigma_t * phi - p)
    design = delta + C2
    rec = round_up_plate(design)
    ok = (dn is not None and dn >= design)
    return delta, design, rec, ok


def pressure_units_100kpa():
    """100 kPa → 各常用压力单位（换算因子为精确常数）。"""
    kPa = 100.0
    return (
        kPa / 1000,        # MPa
        kPa / 100,         # bar
        kPa / 101.325,     # atm
        kPa / 6.89476,     # psi
        kPa / 0.133322,    # mmHg
    )


def pipe_pressure_drop(d_mm, L_m, v, rho, mu, eps_mm=0.0, zeta=0.0):
    """管道压降：Re → 流态 → λ（层流 64/Re；湍流 Haaland）→ Δp（达西+局部）。"""
    d = d_mm / 1000
    eps = eps_mm / 1000
    Re = rho * v * d / mu
    if Re < 2300:
        lam, regime = 64 / Re, "层流"
    elif Re <= 4000:
        lam, regime = 0.03, "过渡（取 λ≈0.03）"
    else:
        a = (eps / d / 3.7) ** 1.11 + 6.9 / Re
        lam = 1.0 / (-1.8 * math.log10(a)) ** 2
        regime = "湍流(Haaland)"
    dp_friction = lam * L_m / d * (rho * v ** 2 / 2)
    dp_local = zeta * (rho * v ** 2 / 2)
    return Re, regime, lam, dp_friction, dp_local, dp_friction + dp_local


def main():
    print("=" * 64)
    print("过控工程工具箱 · PRD 验收用例标准答案（docs/PRD.md 第6节）")
    print("=" * 64)

    print("\n[用例1] 单位换算：100 kPa")
    MPa, bar, atm, psi, mmHg = pressure_units_100kpa()
    print(f"  {MPa:.4f} MPa | {bar:.4f} bar | {atm:.4f} atm | {psi:.4f} psi | {mmHg:.2f} mmHg")

    print("\n[用例2] 壁厚：p=1.6, Di=1000, [σ]t=137.9, φ=0.85, C2=2, δn=12")
    delta, design, rec, ok = wall_thickness(1.6, 1000, 137.9, 0.85, 2.0, 12)
    print(f"  δ={delta:.2f}mm  设计厚度={design:.2f}mm  推荐={rec}mm  {'✔ 满足' if ok else '✘ 不满足'}")

    print("\n[用例3] 壁厚：同上但 δn=8")
    delta, design, rec, ok = wall_thickness(1.6, 1000, 137.9, 0.85, 2.0, 8)
    print(f"  δ={delta:.2f}mm  设计厚度={design:.2f}mm  推荐={rec}mm  {'✔ 满足' if ok else '✘ 不满足（建议取推荐厚度）'}")

    print("\n[用例4] 管道光滑：d=50mm, L=100m, v=1.5, ρ=1000, μ=1.005e-3, ε=0")
    Re, regime, lam, dpf, dpl, dpt = pipe_pressure_drop(50, 100, 1.5, 1000, 1.005e-3, 0.0)
    print(f"  Re={Re:.0f}  {regime}  λ={lam:.4f}  Δp={dpt / 1000:.2f} kPa")

    print("\n[用例5] 管道粗糙+局部：同上 ε=0.05mm，90°弯头×4 (Σζ=3.0)")
    Re, regime, lam, dpf, dpl, dpt = pipe_pressure_drop(50, 100, 1.5, 1000, 1.005e-3, 0.05, 4 * 0.75)
    print(f"  Re={Re:.0f}  {regime}  λ={lam:.4f}  沿程={dpf / 1000:.2f} kPa  局部={dpl / 1000:.2f} kPa  总Δp={dpt / 1000:.2f} kPa")


if __name__ == "__main__":
    main()
