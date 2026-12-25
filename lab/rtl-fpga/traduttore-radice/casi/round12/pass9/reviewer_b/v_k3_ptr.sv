// a timestamp of 80 bits compared with a limit, by the sign of the difference
module t(input clk, input rst_n, input [79:0] now, limit, input inv, output logic [7:0] ev);
  wire [80:0] left = {1'b0, limit} - {1'b0, now};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) ev <= '0; else if (left[80] ^ inv) ev <= ev + 1'b1;
endmodule
