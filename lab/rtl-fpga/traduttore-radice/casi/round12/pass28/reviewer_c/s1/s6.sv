



















module s6(input clk, input [31:0] adr, input we, input [31:0] d, output logic [255:0] v);
 always_ff @(posedge clk) if (we && adr[31:4] == 28'h100) v[adr[3:2]*32 +: 32] <= d;
 always_ff @(posedge clk) if (we && adr[31:4] == 28'h101) v[128 + adr[3:2]*32 +: 32] <= d;
endmodule








