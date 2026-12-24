//C clk=2
module b_dispfin(input clk, input [3:0] d, output reg [3:0] q); integer f; always @(posedge clk) begin q <= d; $display("%d", d); $write("x"); if (d == 3) $strobe("%h", q); end final $display("end"); endmodule
