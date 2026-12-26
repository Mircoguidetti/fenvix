module sub(input [15:0] d, output [15:0] q); assign q = d; endmodule
module t_i1(input clk, input [7:0] a, output bad); wire [15:0] q; sub s(16'({<<{a}}), q); assign bad = q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i2(input clk, input [7:0] a, output bad); function [15:0] f(input [15:0] x); f = x; endfunction assign bad = f(16'({<<{a}})) != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i3(input clk, input [7:0] a, output bad); assign bad = 16'({<<{a}}) != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i4(input clk, input [7:0] a, output bad); wire [15:0] q = {8'd1, 8'({<<{a}})}; assign bad = q != {8'd1, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i5(input clk, input [7:0] a, output bad); wire [15:0] q = 16'({<<{a}}) + 1; assign bad = q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]} + 1; endmodule
module t_i6(input clk, input [7:0] a, output bad); wire [15:0] q = a[0] ? 16'({<<{a}}) : 0; assign bad = a[0] && q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i7(input clk, input [7:0] a, output bad); logic [15:0] q; always_comb begin q = '0; q = q | 16'({<<{a}}); end assign bad = q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i8(input clk, input [7:0] a, output bad); function automatic [15:0] f(input [7:0] x); return 16'({<<{x}}); endfunction assign bad = f(a) != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_i9(input clk, input [7:0] a, output bad); typedef logic [15:0] w; w q; assign q = w'({<<{a}}); assign bad = q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_ia(input clk, input [7:0] a, output bad); typedef struct packed { logic [7:0] h; logic [7:0] l; } s; s q; assign q = '{h: 0, l: {<<{a}}}; assign bad = q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_ib(input clk, input [7:0] a, output bad); logic [15:0] q; assign q = {<<{a}}; assign bad = q != {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7], 8'd0}; endmodule
module t_ic(input clk, input [7:0] a, output bad); logic [15:0] q; always_ff @(posedge clk) q <= {<<{a}}; logic [7:0] b; always_ff @(posedge clk) b <= a; assign bad = q != {b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7], 8'd0}; endmodule
module t_id(input clk, input [7:0] a, output bad); wire [15:0] q; sub s({<<{a}}, q); assign bad = q != {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7], 8'd0}; endmodule
module t_ie(input clk, input [7:0] a, output bad); function [15:0] f(input [15:0] x); f = x; endfunction assign bad = f({<<{a}}) != {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7], 8'd0}; endmodule
module t_if(input clk, input [7:0] a, output bad); function automatic [15:0] f(input [7:0] x); return {<<{x}}; endfunction assign bad = f(a) != {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7], 8'd0}; endmodule
module t_ig(input clk, input [7:0] a, output bad); logic [15:0] q; always_comb q = a[0] ? {<<{a}} : 16'd0; assign bad = a[0] && q != {8'd0, a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_ih(input clk, input [7:0] a, output bad); logic [2:0] p; logic [4:0] q; always_comb {<<{p, q}} = a; assign bad = {p, q} != {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t_ii(input clk, input [11:0] a, output bad); logic [2:0] p; logic [4:0] q; always_comb {<<{p, q}} = a; assign bad = {p, q} != {a[4],a[5],a[6],a[7],a[8],a[9],a[10],a[11]}; endmodule
module t_ij(input clk, input [11:0] a, output bad); logic [2:0] p; logic [4:0] q; always_comb {>>{p, q}} = a; assign bad = {p, q} != a[11:4]; endmodule
module t_ik(input clk, input [8:0] a, output bad); logic [8:0] q; assign q = {<<4{a}}; assign bad = q != {a[3:0], a[7:4], a[8]}; endmodule
module t_il(input clk, input [8:0] a, output bad); logic [8:0] q; always_comb {<<4{q}} = a; assign bad = q != {a[0], a[4:1], a[8:5]}; endmodule
module t_im(input clk, input [8:0] a, output bad); logic [2:0] p; logic [5:0] q; always_ff @(posedge clk) {<<3{p, q}} <= a; logic [8:0] b; always_ff @(posedge clk) b <= a; assign bad = {p, q} != {b[2:0], b[5:3], b[8:6]}; endmodule
module t_in(input clk, input [8:0] a, output bad); logic [15:0] q; assign q = {>>{a}}; assign bad = q != {a, 7'd0}; endmodule
module t_io(input clk, input [8:0] a, output bad); logic [15:0] q; assign q = {>>4{a[3:0], a}}; assign bad = q != {a[3:0], a, 3'd0}; endmodule
module t_ip(input clk, input [7:0] a, output bad); logic [7:0] v [2]; assign v = '{a, 8'd3}; logic [15:0] q; assign q = {<<8{v}}; assign bad = q != {8'd3, a}; endmodule
module t_iq(input clk, input [15:0] a, output bad); logic [7:0] v [2]; assign v = {<<8{a}}; assign bad = {v[0], v[1]} != {a[7:0], a[15:8]}; endmodule
