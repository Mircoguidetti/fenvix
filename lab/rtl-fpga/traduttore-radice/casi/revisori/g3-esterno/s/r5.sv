module q(input logic clk, input logic rst_n, input logic rst, input logic [3:0] a, input logic [3:0] b, output logic [3:0] o, output logic [3:0] p);
wire r = ~rst_n; reg [3:0] n; reg [3:0] u; always @(posedge clk or posedge r) if (r) begin n <= 4'd5; u <= 0; end else begin n <= n + a; u <= n; end assign o = u, p = 0;
endmodule
