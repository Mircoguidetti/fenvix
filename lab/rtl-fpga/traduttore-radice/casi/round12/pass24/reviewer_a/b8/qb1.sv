module qb1(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [7:0] c = 0; logic [7:0] d = 0; always @(posedge clk) begin c = c + 1; if (c[0]) d = c; else begin d <= d + 1; end end assign o = d; assign {e1,e2,e3,e4,e5} = 0;
endmodule
