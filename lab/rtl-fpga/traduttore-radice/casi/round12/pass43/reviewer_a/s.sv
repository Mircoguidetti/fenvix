module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
//@@
module d1(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = v;
endmodule
//@@
module d2(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = v >>> 3;
endmodule
//@@
module d3(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = 64'(v < 0);
endmodule
//@@
module d4(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = v * 40'sd3;
endmodule
//@@
module d5(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = 40'(v);
endmodule
//@@
module d6(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = longint'(v);
endmodule
//@@
module d7(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 always_comb y = v + 40'sd0;
endmodule
//@@
module d8(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = (x[0] ? v : 40'sd1);
endmodule
//@@
module d9(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 function automatic signed [39:0] f(input logic signed [3:0][3:0] q); return q; endfunction assign y = f(v);
endmodule
//@@
module e1(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 typedef struct packed {logic signed [3:0][3:0] f; logic [3:0] g;} s_t; s_t s; assign s = {v, 4'd1}; wire [3:0] t2 = s.f[1]; assign y = 40'(s.f) + t2;
endmodule
//@@
module e2(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 logic signed [3:0][3:0] m [2]; assign m[0]=v; assign m[1]=~v; wire [3:0] t2 = m[0][1]; assign y = 40'(m[x[0]]) + t2;
endmodule
//@@
module e3(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = 40'(v) ; function automatic logic [3:0] h(input logic signed [3:0][3:0] q); return q[1]; endfunction wire [3:0] t2 = h(v);
endmodule
//@@
module e4(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 typedef logic signed [3:0][3:0] vv_t; vv_t w; assign w = v; assign y = 40'(w);
endmodule
//@@
module e5(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 typedef logic signed [3:0][3:0] vv_t; vv_t w; assign w = v; wire [3:0] t2 = w[2]; assign y = 40'(w+1);
endmodule
//@@
module e6(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 logic signed [1:0][1:0][3:0] w; assign w = v; wire [3:0] t2 = w[1][0]; assign y = 40'(w[1]);
endmodule
//@@
module e7(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = signed'(v);
endmodule
//@@
module e8(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = 40'(signed'(v));
endmodule
//@@
module e9(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 localparam logic signed [3:0][3:0] C = 16'hf123; localparam [3:0] D = C[1]; assign y = 40'(C) + D + x;
endmodule
//@@
module g1(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 sub u(.v, .y); 
endmodule
//@@
module g2(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = $signed(v) + 40'(v);
endmodule
//@@
module g3(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 int zz; always_comb begin zz = int'(v); y = zz; end
endmodule
//@@
module g4(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 always_comb case (40'(v)) 40'hff_ffff_8000: y = 1; default: y = 2; endcase
endmodule
//@@
module g5(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = {4{v[1]}} + (40'(v) >>> 2);
endmodule
//@@
module g6(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 logic signed [3:0][3:0] r; always_ff @(posedge clk) begin r <= v; r[0] <= 3; end assign y = 40'(r);
endmodule
