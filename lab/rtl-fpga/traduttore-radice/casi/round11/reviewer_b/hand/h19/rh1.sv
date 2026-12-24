//C clk=2
module rh1(input clk, input rst, input en, input [7:0] d, output reg [7:0] q, output reg [7:0] n); reg div; always @(posedge clk or posedge rst) if (rst) div <= 1'b0; else div <= ~div; always @(posedge div or posedge rst) if (rst) begin q <= 8'hA5; n <= 8'd10; end else begin q <= d; n <= n + 1; end endmodule
