module x14(input logic clk, rst, input logic [7:0] a, output logic [7:0] y); logic [7:0] q[$clog2(9)]; always_ff @(posedge clk, posedge rst) if (rst) q <= '{8'h1,8'h2,8'h3,8'h4}; else q <= '{a, q[0], q[1], q[2]}; assign y = q[$high(q)] ^ $bits(q) ^ $size(q);
endmodule
