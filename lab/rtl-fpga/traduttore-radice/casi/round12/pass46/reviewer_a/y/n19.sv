module n19(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 union packed {logic [15:0] w; logic [1:0][7:0] b;} u; always_ff @(posedge clk) begin if (en) u.w <= {a, b}; else u.b[i[0]] <= s; end assign q = u.w; assign o = u.b[1];
endmodule
