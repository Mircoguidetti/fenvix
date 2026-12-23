module q(input logic clk, input logic rst_n, input logic rst, input logic [3:0] a, input logic [3:0] b, output logic [3:0] o, output logic [3:0] p);
reg [3:0] n = 4'd9; reg [3:0] u; always @(posedge clk) if (rst) begin n[1:0] <= 2'd1; u <= 0; end else begin if (a[0]) n[1:0] <= b[1:0]; u <= n; end assign o = u, p = 0;
endmodule
