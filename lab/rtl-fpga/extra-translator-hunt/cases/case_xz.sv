//@ c_casez - clk=2
module c_casez(input clk, input [7:0] a, output logic [3:0] o, output logic [3:0] p);
  always_comb begin casez (a) 8'b1???????: o = 7; 8'b01??_???1: o = 6; 8'b0000_zz00: o = 5; {4'b0, 4'b1?0?}: o = 4; default: o = a[3:0]; endcase
  casex (a) 8'bx1x1_0000: p = 1; 8'b0xxx_xxxx: p = 2; 8'h8z: p = 3; default: p = 4; endcase end
endmodule
//@ c_casez_var - clk=2
module c_casez_var(input clk, input [3:0] a, b, input s, output logic [1:0] o); wire [3:0] pat = s ? 4'b1z0z : b; always_comb casez (a) pat: o = 1; b: o = 2; default: o = 3; endcase endmodule
//@ c_case_z_plain - clk=2
module c_case_z_plain(input clk, input [2:0] a, output logic [1:0] o, p); always_comb begin case (a) 3'b1zz: o = 1; 3'b0x1: o = 2; 3'b010: o = 3; default: o = 0; endcase case (a) 3'b11x: p = 1; 3'b111: p = 2; default: p = 0; endcase end endmodule
//@ c_inside - clk=2
module c_inside(input clk, input [7:0] a, b, output logic [2:0] o, output [3:0] f);
  always_comb case (a) inside [8'd3:8'd9]: o = 1; 8'b1?1?_0000: o = 2; [8'd200:8'hff]: o = 3; 8'd77: o = 4; default: o = 0; endcase
  assign f[0] = a inside {8'd1, [8'd5:8'd7], 8'b11??_??00}; assign f[1] = !(a inside {[b:8'hf0], 8'hff}); assign f[2] = a ==? 8'b1x0x_1zz0; assign f[3] = a !=? 8'b1111_xxxx;
endmodule
//@ c_inside_signed - clk=2
module c_inside_signed(input clk, input signed [7:0] a, output [1:0] f); assign f[0] = a inside {[-8'sd5:8'sd5]}; assign f[1] = a inside {[-5:5], -100}; endmodule
//@ c_unique - clk=2
module c_unique(input clk, input [2:0] a, output logic [2:0] o, p, q); always_comb begin unique case (a) 1: o = 3; 2: o = 5; 4: o = 6; default: o = 0; endcase priority case (1'b1) a[2]: p = 1; a[1]: p = 2; a[0]: p = 3; default: p = 4; endcase unique if (a == 1) q = 1; else if (a == 2) q = 2; else q = 7; end endmodule
//@ c_unique_nodef - clk=2
module c_unique_nodef(input clk, input [2:0] a, output logic [2:0] o, output logic [2:0] p); always_comb begin o = 1; unique case (a) 1: o = 3; 2: o = 5; endcase end always_comb begin p = '0; unique0 case (1'b1) a[0]: p = 1; a[1]: p = 2; endcase end endmodule
//@ c_unique_incomplete - clk=2
module c_unique_incomplete(input clk, input [2:0] a, output logic [2:0] o); always_comb unique case (a) 1: o = 3; 2: o = 5; 4: o = 7; endcase endmodule
//@ c_full_parallel - clk=2
module c_full_parallel(input clk, input [1:0] a, input [3:0] d, output reg [3:0] o, output reg [3:0] p); always @* case (a) /*synthesis full_case parallel_case*/ 0: o = d; 1: o = ~d; 2: o = 0; endcase
 always @* (* full_case, parallel_case *) case (1'b1) a[0]: p = d; a[1]: p = 1; endcase endmodule
//@ c_case_widths - clk=2
module c_case_widths(input clk, input [3:0] a, input signed [3:0] s, output logic [2:0] o, p, q); always_comb begin case (a) 5'd17: o = 1; 3'd7: o = 2; -1: o = 3; 15: o = 4; default: o = 0; endcase case (s) -4'sd1: p = 1; -2: p = 2; 4'd13: p = 3; default: p = 0; endcase case (s) -1: q = 1; 4'sd3: q = 2; -8: q = 3; default: q = 0; endcase end endmodule
//@ c_case_expr_items - clk=2
module c_case_expr_items(input clk, input [3:0] a, b, c, output logic [2:0] o); always_comb case (a) b: o = 1; c: o = 2; b + c: o = 3; b & c: o = 4; default: o = 5; endcase endmodule
//@ c_case_big - clk=2
module c_case_big(input clk, input [69:0] a, output logic [2:0] o); always_comb casez (a) 70'h1: o = 1; {1'b1, 69'bz}: o = 2; {5'b0, 65'h1_0000_0000_0000_0000}: o = 3; {2'b01, {68{1'bz}}}: o = 4; default: o = {a[0], a[69], a[35]}; endcase endmodule
//@ c_x_assign - clk=2
module c_x_assign(input clk, input [1:0] a, input [3:0] d, output logic [3:0] o, output [3:0] p, output q, output [3:0] r); always_comb case (a) 0: o = d; 1: o = 4'bx; 2: o = 4'b1xx0; default: o = 4'bz01x; endcase assign p = a[0] ? d : 4'bzzzz; assign q = d == 4'b1x0x; assign r = d + 4'bx; endmodule
//@ c_x_eqcase - clk=2
module c_x_eqcase(input clk, input [3:0] d, output [5:0] q); assign q[0] = d === 4'b1x01; assign q[1] = d !== 4'bzzzz; assign q[2] = d === 4'd3; assign q[3] = $isunknown(d); assign q[4] = (d ^ d) === 4'b0; assign q[5] = d[0] === 1'bx ? d[1] : d[2]; endmodule
//@ c_tri_mux - clk=2
module c_tri_mux(input clk, input [2:0] en, input [7:0] a, b, c, output [7:0] y, output [7:0] w); tri [7:0] bus; assign bus = en[0] ? a : 8'bz; assign bus = en[1] ? b : 8'bz; assign bus = en[2] ? c : 8'bz; assign y = bus; wand [7:0] wa; assign wa = a; assign wa = b; assign w = wa; endmodule
//@ c_tri_pull - clk=2
module c_tri_pull(input clk, input en, input [3:0] a, output [3:0] y, z); tri1 [3:0] p; tri0 [3:0] q; assign p = en ? a : 4'bz; assign q = en ? a : 4'bz; assign y = p; assign z = q; endmodule
//@ c_wor - clk=2
module c_wor(input clk, input [3:0] a, b, output [3:0] y); wor [3:0] w; assign w = a; assign w = b & 4'h3; assign y = ~w; endmodule
//@ c_nested_case_reg - clk=2
module c_nested_case_reg(input clk, input [3:0] a, output logic [3:0] s); always_ff @(posedge clk) case (s[1:0]) 0: case (a[1:0]) 0: s <= 1; 1: s <= s + 1; endcase 1: if (a[3]) s <= 4'd6; 2: casez ({a, s}) 8'b1???_??1?: s <= 4'd9; default: s <= a; endcase default: begin s[3:2] <= a[1:0]; s[0] <= ^a; end endcase endmodule
