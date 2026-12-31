// 64 little cores, each one with its program, registers and data memory
module core #(parameter ID = 0)(input logic clk, rst, input logic iw, input logic [7:0] ia, input logic [23:0] id, input logic [15:0] ni, output logic [15:0] no, output logic halt);
 logic [23:0] im [256]; logic [15:0] rf [8]; logic [15:0] dm [128]; logic [7:0] pc; logic [23:0] ir; logic [15:0] a, b, y; logic v; logic [15:0] ld;
 assign a = rf[ir[18:16]], b = ir[15] ? {{8{ir[7]}}, ir[7:0]} : rf[ir[10:8]];
 always_comb begin y = 0; case (ir[23:20]) 0: y = a + b; 1: y = a - b; 2: y = a & b; 3: y = a | b; 4: y = a ^ b; 5: y = a << b[3:0]; 6: y = $signed(a) >>> b[3:0]; 7: y = a * b; 8: y = dm[a[6:0] + b[6:0]]; 9: y = ni; 10: y = ID; 11: y = 16'($signed(a) < $signed(b)); default: y = b; endcase end
 always_ff @(posedge clk) if (iw) im[ia] <= id;
 always_ff @(posedge clk) ir <= im[pc];
 always_ff @(posedge clk) if (rst) begin pc <= 0; v <= 0; halt <= 0; no <= ID; end else if (!halt) begin v <= 1; pc <= pc + 1; if (v) begin if (ir[23:20] < 12) rf[ir[13:11]] <= y; if (ir[23:20] == 12) dm[a[6:0]] <= rf[ir[13:11]]; if (ir[23:20] == 13) no <= a; if (ir[23:20] == 14 && a != 0) begin pc <= ir[7:0]; v <= 0; end if (ir[23:20] == 15) halt <= 1; end end
endmodule
module t #(N=64)(input logic clk, rst, iw, input logic [5:0] sel, input logic [7:0] ia, input logic [23:0] id, input logic [15:0] in, output logic [15:0] out, output logic [N-1:0] h); logic [15:0] c [N+1]; assign c[0] = in, out = c[N]; for (genvar i = 0; i < N; i++) core #(i) u(.clk, .rst, .iw(iw && sel == i), .ia, .id, .ni(c[i]), .no(c[i+1]), .halt(h[i])); endmodule
