module qb3(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [15:0] acc; initial acc = 0; always_ff @(posedge clk) begin acc[7:0] <= acc[7:0] + a; {acc[15:8]} <= acc[15:8] + b; end logic [7:0] l = 0, h = 0; always_ff @(posedge clk) begin l <= l + a; h <= h + b; end assign e1 = acc != {h, l}; assign {e2,e3,e4,e5} = 0; assign o = 0;
endmodule
