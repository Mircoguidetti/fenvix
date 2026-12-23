module q(input logic clk, input logic rst_n, input logic rst, input logic [3:0] a, input logic [3:0] b, output logic [3:0] o, output logic [3:0] p);
reg [3:0] id; reg [3:0] u; always @(posedge clk or negedge rst_n) if (!rst_n) begin id <= 4'd6; u <= 0; end else begin u <= id ^ a; end assign o = u, p = 0;
endmodule
