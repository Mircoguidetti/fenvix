//C clk=2
module a_lsb1(input clk, input [31:2] adr, input [0:0] we, input [31:0] d [0:1], output logic [31:0] q [1:0], output logic [31:2] nx);
 always_ff @(posedge clk) begin if (we[0]) q[adr[2]] <= d[~adr[2]]; nx <= adr + 1; end
endmodule
