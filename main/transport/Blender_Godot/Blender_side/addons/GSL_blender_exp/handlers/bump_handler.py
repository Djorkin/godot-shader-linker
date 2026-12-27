# SPDX-FileCopyrightText: 2025 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later



def handle(n, node_info: dict, params: dict, mat) -> None:
    params["invert"] = bool(n.invert)
