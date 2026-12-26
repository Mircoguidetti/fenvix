// ==sm_mix
module t(input [7:0] a, input signed [7:0] x, output reg [7:0] q);
always_comb case (a) 8'd1: q = x >>> 1; 8'd2: q = {x[7], x[7:1]}; default: q = (x + 8'sd1) >>> 1; endcase
endmodule
// ==if_order
module t(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg v);
wire [3:0] lim = 4'd9; reg [3:0] c;
always @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; v <= 0; q <= 0; end else if (c == lim[3:0]) begin c <= 0; v <= 1; q <= d; end else begin c <= c + 1; v <= 0; end
endmodule
// ==pin_slice
module sub(input [3:0] sel, input [7:0] d, output reg [7:0] q); always_comb case (sel) 4'h0: q = d; 4'ha: q = ~d; default: q = 8'h55; endcase endmodule
module t(input [7:0] d, output [7:0] q);
wire [5:0] opts = 6'h2a;
sub u(.sel(opts[5:2]), .d(d), .q(q));
endmodule
// ==pin_slice2
module sub(input [3:0] sel, input [7:0] d, output reg [7:0] q); always_comb case (sel) 4'h0: q = d; 4'h2: q = ~d; default: q = 8'h55; endcase endmodule
module t(input [7:0] d, output [7:0] q);
wire [5:0] opts = 6'h2a;
sub u(.sel(opts[7:4]), .d(d), .q(q));
endmodule
// ==wire_pin
module sub(input [3:0] sel, input [7:0] d, output reg [7:0] q); always_comb case (sel) 4'h0: q = d; 4'h2: q = ~d; default: q = 8'h55; endcase endmodule
module t(input [7:0] d, output [7:0] q);
wire [5:0] opts; assign opts[3:0] = 4'ha; assign opts[5:4] = 2'd2; wire [3:0] s = opts[7:4];
sub u(.sel(s), .d(d), .q(q));
endmodule
