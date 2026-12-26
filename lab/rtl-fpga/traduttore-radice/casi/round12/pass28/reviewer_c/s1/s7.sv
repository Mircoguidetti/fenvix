























module s7(input clk, input [31:0] adr, input we, input [31:0] d, output logic [255:0] v);
 always_ff @(posedge clk) if (we && adr < 16) v[adr[4:2]*32 +: 32] <= d;
 always_ff @(posedge clk) if (we && adr >= 16 && adr < 32) v[adr[4:2]*32 +: 32] <= d;
endmodule




