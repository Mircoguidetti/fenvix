module q(input logic clk, input logic rst_n, input logic rst, input logic [3:0] a, input logic [3:0] b, output logic [3:0] o, output logic [3:0] p);
reg [3:0] id; reg [3:0] u; always @(posedge clk) if (rst) begin id <= 4'd6; u <= 0; end else u <= id ^ a; assign o = u, p = 0;
endmodule
