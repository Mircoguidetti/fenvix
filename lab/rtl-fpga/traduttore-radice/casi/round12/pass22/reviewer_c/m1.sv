module t18(input clk, input [7:0] a, output logic [7:0] y,e); assign y = {<<3{a}}; assign e={a[2:0],a[5:3],a[7:6]}; endmodule
module t19(input clk, input [7:0] a, output logic [7:0] y,e); always_comb {<<3{y}} = a; assign e={a[2:0],a[5:3],a[7:6]}; endmodule
module t20(input clk, input [7:0] a, output logic [7:0] y,e); assign y = {<<4{a[4:0], a[7:5]}}; assign e={a[0],a[7:5],a[4:1]}; endmodule
module t21(input clk, input [7:0] a, output logic [7:0] y,e); logic [3:0] p; logic [3:0] q; always_comb {>>{p,q}} = {<<4{a}}; assign y={q,p}; assign e=a; endmodule
module t22(input clk, input [7:0] a, output logic [15:0] y,e); assign y = {<<{a}}; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'b0}; endmodule
module t23(input clk, input [7:0] a, output logic [15:0] y,e); assign y = {>>{a}}; assign e={a,8'b0}; endmodule
module t24(input clk, input [7:0] a, output logic [15:0] y,e); assign y = {>>{a, 4'h3}}; assign e={a,8'h30}; endmodule
module t25(input clk, input [7:0] a, output logic [15:0] y,e); always_ff @(posedge clk) y <= {<<4{a}}; always_ff @(posedge clk) e<={a[3:0],a[7:4],8'b0}; endmodule
module t26(input clk, input [7:0] a, output logic [15:0] y,e); logic [3:0] n; always_comb {<<{n}} = a; assign y=n; assign e={a[4],a[5],a[6],a[7]}; endmodule
module t27(input clk, input [7:0] a, output logic [15:0] y,e); logic [3:0] n; always_comb {>>{n}} = a; assign y=n; assign e=a[7:4]; endmodule
module t28(input clk, input [7:0] a, output logic [15:0] y,e); wire [7:0] n = {<<2{a}}; assign y=n; assign e={a[1:0],a[3:2],a[5:4],a[7:6]}; endmodule
module t29(input clk, input [7:0] a, output logic [15:0] y,e); logic [3:0] m[2]; assign m = {<<4{a}}; assign y={m[0],m[1]}; assign e={a[3:0],a[7:4]}; endmodule
module t30(input clk, input [7:0] a, output logic [15:0] y,e); assign y = a[0] ? {<<{a}} : 16'h0; assign e=a[0]?{a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'b0}:0; endmodule
module t31(input clk, input [7:0] a, output logic [15:0] y,e); function automatic [15:0] f(input [7:0] a); return {<<{a}}; endfunction assign y=f(a); assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'b0}; endmodule
module t32(input clk, input [7:0] a, output logic [15:0] y,e); logic [11:0] n; always_comb {<<4{n}} = {a,4'd5}; assign y=n; assign e={4'd5,a[3:0],a[7:4]}; endmodule
module t33(input clk, input [7:0] a, output logic [15:0] y,e); logic [3:0] p,q; always_comb {<<4{p,q}} = a; assign y={p,q}; assign e={a[3:0],a[7:4]}; endmodule
module t34(input clk, input [7:0] a, output logic [15:0] y,e); logic [2:0] p; logic [4:0] q; always_comb {<<{p,q}} = a; assign y={p,q}; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t35(input clk, input [7:0] a, output logic [15:0] y,e); logic [2:0] p; logic [4:0] q; always_ff @(posedge clk) {<<{p,q}} <= a; assign y={p,q}; always_ff @(posedge clk) e<={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module t36(input clk, input [7:0] a, output logic [15:0] y,e); logic [15:0] z; initial z={<<{8'h1}}; assign y=z; assign e=16'h8000; endmodule
module t37(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic [15:0] z={<<{8'h1}}; assign y=z; assign e=16'h8000; endmodule
module t38(input clk, input [7:0] a, output logic [15:0] y,e); logic [15:0] z={<<{8'h1}}; assign y=z; assign e=16'h8000; endmodule
