"""resets that are registers themselves: a soft reset, a watchdog, a reset that has gone through one or two registers, one made of a counter, a register that clears itself; and what looks at the registers that they clear. (The proof
once took for granted that a register is already clear when its reset is active.)"""


def make(name, r):
    W = r.choice([1, 2, 4, 8]); L = []; high = r.random() < .5; first = r.random() < .5; main = " or negedge rst_n" if first else ""; begin = lambda x, y: f"if (!rst_n) begin {x} end else begin {y} end"
    source = r.choice(["cmd == 2'd2", "&cnt", "cnt == 3'd5 && en", "~en", "q0 == '1", "cmd[0] & ~en"]); L.append("logic [2:0] cnt; logic r0, r1, r2; logic [1:0] st;")
    L.append(f"always_ff @(posedge clk{main}) {begin('cnt <= 0; r0 <= 0; r1 <= 0;', f'''cnt <= {r.choice(['cnt + 1', 'en ? 0 : cnt + 1'])}; r0 <= {source}; r1 <= r0;''')}")
    pick = r.choice(["r0", "r0", "r1", "r0 | r1", "r0 & ~cmd[1]"]); L.append(f"assign r2 = {'' if high else '~'}({pick});"); edge = "posedge" if high else "negedge"; on = "r2" if high else "!r2"; name_ = r.choice(["r2", "r2", "r0"]); edge, on = ("posedge", "r0") if name_ == "r0" else (edge, on)
    kinds = [f"q0 + {r.choice(['1', 'd', 'q1'])}", "d", "en ? d : q0", "q0 ^ d"]; value = lambda: r.choice(["'0", "'1", f"{W}'d{r.randrange(1 << W)}", "'0"])
    L.append(f"always_ff @(posedge clk or {edge} {name_}) if ({on}) q0 <= {value()}; else q0 <= {r.choice(kinds)};")
    L.append(r.choice([f"always_ff @(posedge clk or {edge} {name_}) if ({on}) begin q1 <= {value()}; st <= 0; end else begin if (en) q1 <= q0; st <= st + 1; end", f"always_ff @(posedge clk) begin q1 <= q0; st <= {{st[0], {on}}}; end",
                       f"always @(posedge clk or {edge} {name_}) if ({on}) begin q1 = {value()}; st = 0; end else begin q1++; if (cmd[0]) st++; end"]))
    L.append(r.choice([f"always_ff @(posedge clk) if (cmd == 2'd1) q2 <= q0; else if ({on}) q2 <= q1;", f"always_ff @({r.choice(['negedge', 'posedge'])} clk) q2 <= q0 ^ q1;", "always_latch if (!clk) q2 = q0;" if W > 1 else "always_ff @(posedge clk) q2 <= q2 ^ q0;"]))
    return "//C clk=2\n" + "\n".join([f"module {name}(input logic clk, rst_n, en, input logic [1:0] cmd, input logic [{W-1}:0] d, output logic [{W-1}:0] q0, q1, q2, output logic [1:0] o, output logic x);", *L, f"assign o = st; assign x = {r.choice(['^q0', 'r1', 'q0 == q1', 'r2'])};", "endmodule"]) + "\n"
