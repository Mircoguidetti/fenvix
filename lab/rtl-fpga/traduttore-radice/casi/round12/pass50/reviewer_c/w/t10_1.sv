`define SZ 1
// vector ALU of N lanes, each lane an instance with a big op case, widths 8/16/32 by carry kill, saturation, mask, accumulate, predicates
module lane (input logic [4:0] op, input logic [1:0] sw, input logic [31:0] a, b, c, input logic [3:0] m, output logic [31:0] y, output logic [3:0] p);
  logic [31:0] s; logic [3:0] kc, co, ov, eq, lt; logic [31:0] bb; logic su; logic [3:0][8:0] t; logic cy; logic [63:0] pr;
  assign su = op inside {5'd1, 5'd3, [5'd6:5'd9]}; assign bb = b ^ {32{su}}; assign kc = sw == 0 ? 4'b1111 : sw == 1 ? 4'b0101 : 4'b0001;
  always_comb begin cy = 0; for (int i = 0; i < 4; i++) begin t[i] = {1'b0, a[8*i +: 8]} + {1'b0, bb[8*i +: 8]} + 9'(kc[i] ? su : cy); cy = t[i][8]; s[8*i +: 8] = t[i][7:0]; co[i] = cy; ov[i] = (a[8*i+7] == bb[8*i+7]) && s[8*i+7] != a[8*i+7]; eq[i] = a[8*i +: 8] == b[8*i +: 8]; end
    for (int i = 0; i < 4; i++) lt[i] = s[8*i+7] ^ ov[i]; end
  function automatic logic [3:0] sp(input logic [3:0] x, input logic [1:0] w); return w == 0 ? x : w == 1 ? {x[3], x[3], x[1], x[1]} : {4{x[3]}}; endfunction
  always_comb begin y = '0; p = '0; pr = '0; unique case (op) 0, 1: y = s; 2, 3: for (int i = 0; i < 4; i++) y[8*i +: 8] = sp(ov, sw)[i] ? {(sp({a[31], a[23], a[15], a[7]}, sw)[i]) ^ !(kc[(i + 1) % 4]), {7{!sp({a[31], a[23], a[15], a[7]}, sw)[i]}}} : s[8*i +: 8];
    4: y = a & b; 5: y = a ^ b; 6: for (int i = 0; i < 4; i++) y[8*i +: 8] = sp(lt, sw)[i] ? a[8*i +: 8] : b[8*i +: 8]; 7: for (int i = 0; i < 4; i++) y[8*i +: 8] = sp(lt, sw)[i] ? b[8*i +: 8] : a[8*i +: 8]; 8: p = sp(lt, sw); 9: p = sp(~co, sw); 10: p = sw == 0 ? eq : sw == 1 ? {{2{&eq[3:2]}}, {2{&eq[1:0]}}} : {4{&eq}};
    11: case (sw) 0: for (int i = 0; i < 4; i++) y[8*i +: 8] = a[8*i +: 8] << b[8*i +: 3]; 1: for (int i = 0; i < 2; i++) y[16*i +: 16] = a[16*i +: 16] << b[16*i +: 4]; default: y = a << b[4:0]; endcase
    12: case (sw) 0: for (int i = 0; i < 4; i++) y[8*i +: 8] = $signed(a[8*i +: 8]) >>> b[8*i +: 3]; 1: for (int i = 0; i < 2; i++) y[16*i +: 16] = $signed(a[16*i +: 16]) >>> b[16*i +: 4]; default: y = $signed(a) >>> b[4:0]; endcase
    13: case (sw) 0: for (int i = 0; i < 4; i++) y[8*i +: 8] = a[8*i +: 8] * b[8*i +: 8] + c[8*i +: 8]; 1: for (int i = 0; i < 2; i++) y[16*i +: 16] = a[16*i +: 16] * b[16*i +: 16] + c[16*i +: 16]; default: y = a * b + c; endcase
    14: begin pr = $signed(a) * $signed(b); y = pr[62:31] + 32'(pr[30]); if (a == b && a == 32'h8000_0000) y = 32'h7fff_ffff; end 15: y = {24'b0, a[7:0]} + {24'b0, a[15:8]} + {24'b0, a[23:16]} + {24'b0, a[31:24]}; 16: y = 32'($countones(a)); 17: begin y = 32; for (int i = 0; i < 32; i++) if (a[i]) y = 31 - i; end 18: y = {<<{a}}; 19: y = {a[7:0], a[15:8], a[23:16], a[31:24]}; default: y = c; endcase
    for (int i = 0; i < 4; i++) if (!m[i]) y[8*i +: 8] = c[8*i +: 8]; end
endmodule
module t10 #(parameter int N = `ifdef SZ `SZ `else 2 `endif) (input logic clk, input logic [4:0] op, input logic [1:0] sw, input logic [N-1:0][31:0] a, b, c, input logic [N-1:0][3:0] m, output logic [N-1:0][31:0] y, output logic [N-1:0][3:0] p);
  logic [N-1:0][31:0] yy, ar, br, cr; logic [N-1:0][3:0] pp, mr; logic [4:0] o; logic [1:0] w; always_ff @(posedge clk) begin ar <= a; br <= b; cr <= c; mr <= m; o <= op; w <= sw; y <= yy; p <= pp; end
  for (genvar i = 0; i < N; i++) begin : g lane u (.op(o), .sw(w), .a(ar[i]), .b(br[i]), .c(cr[i]), .m(mr[i]), .y(yy[i]), .p(pp[i])); end
endmodule
