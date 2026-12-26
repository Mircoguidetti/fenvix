// ==powsel
module t(input clk, input signed [3:0] x, input [7:0] u, output reg [15:0] q, output reg [7:0] r, output s);
reg [255:0] m;
always @(posedge clk) begin q <= u * (x ** 2); r <= {u} > (x**3) ? 1 : 2; end
assign s = (x**2) == u;
endmodule
// ==rep_task
module t(input [1:0] a, b, output reg [7:0] q);
task tt; output [7:0] z; begin z = 0; repeat (a + b) z = z + 1; end endtask
always @* tt(q);
endmodule
// ==rep_fn
module t(input [1:0] a, b, output [7:0] q);
function [7:0] f(input [1:0] x, y); f = 0; repeat (x + y) f = f + 1; endfunction
assign q = f(a, b);
endmodule
// ==past_gen
module t(input clk, input [3:0] a, output reg [3:0] q);
genvar i; generate for (i=0;i<4;i++) begin : g wire x = a[i]; always @(posedge clk) q[i] <= $rose(x); end endgenerate
endmodule
// ==past_inst
module s(input clk, input a, output reg q); wire x = ~a; always @(posedge clk) q <= $rose(x); endmodule
module t(input clk, input [3:0] a, output [3:0] q);
s u[3:0](clk, a, q);
endmodule
// ==past_prop
module t(input clk, input [1:0] a, output [1:0] q);
genvar i; generate for (i=0;i<2;i++) begin : g wire x = a[i]; assign q[i] = $past(x, 1, 1'b1, @(posedge clk)); end endgenerate
endmodule
// ==list_ret
module t(input [1:0] a, output [3:0] q);
typedef logic [0:3] v_t;
function v_t f(input [1:0] x); return '{x[0], x[1], 1'b0, 1'b1}; endfunction
assign q = f(a);
endmodule
// ==list_port
module s(input logic [0:3] x, output [3:0] y); assign y = x; endmodule
module t(input [1:0] a, output [3:0] q);
s u(.x('{a[0], a[1], 1'b0, 1'b1}), .y(q));
endmodule
// ==list_arg
module t(input [1:0] a, output [3:0] q);
function [3:0] f(input logic [0:3] x); f = x; endfunction
assign q = f('{a[0], a[1], 1'b0, 1'b1});
endmodule
// ==list_cmp
module t(input [1:0] a, output q);
typedef logic [0:3] v_t; v_t v; assign v = {a, a};
assign q = v == v_t'{a[1], a[0], 1'b0, 1'b1};
endmodule
// ==list_cast
module t(input [1:0] a, output [3:0] q);
typedef logic [0:3] v_t;
assign q = v_t'{a[0], a[1], 1'b0, 1'b1} ^ 4'd0;
endmodule
// ==list_reg
module t(input clk, input [1:0] a, output reg [0:3] q);
always_ff @(posedge clk) q <= '{a[0], a[1], 1'b0, 1'b1};
endmodule
// ==list_param
module t(input [1:0] a, output [3:0] q);
localparam logic [0:3] K = '{1, 0, 0, 0};
assign q = K ^ {2'b0, a};
endmodule
// ==assert_else
module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) assert (c); else q <= q + 1;
endmodule
// ==assert_mac
`define A(x) assert (x);
module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) `A(c) else q <= q + 1;
endmodule
// ==assert_msg
module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) assert (c) $display("a;b"); else q <= q + 1;
endmodule
// ==assert_def
module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) assert #0 (c); else q <= q + 1;
endmodule
