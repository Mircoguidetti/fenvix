module r13(input logic clk, rst, input logic [7:0] a, output logic [7:0] y); logic [7:0] n, r; always @(*) begin if (rst) n = 0; else n = r + a; end always @(posedge clk) r = n; assign y = r;
endmodule
