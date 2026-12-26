module s1(input signed [15:0] i, input [7:0] d, output logic [15:0] v);
 always_comb begin v[7:0] = d; if (i >= 0 && i < 8) v[i] = d[0]; end
 always_comb begin v[15:8] = d; if (i >= 8 && i < 16) v[i] = d[1]; end
endmodule
module s2(input signed [15:0] i, input [7:0] d, output logic [15:0] v);
 always_comb begin v[7:0] = d; if (i > -1 && i < 8) v[i] = d[0]; end
 always_comb begin v[15:8] = d; if (i >= 8 && i < 16) v[i] = d[1]; end
endmodule
module s3(input [15:0] i, input [7:0] d, output logic [15:0] v);
 always_comb begin v[7:0] = d; if (i < 8) v[i] = d[0]; end
 always_comb begin v[15:8] = d; if (i >= 8 && i < 16) v[i] = d[1]; end
endmodule
module s4(input clk, input [15:0] i, input [7:0] d, output logic [63:0] v);
 always_comb begin v[31:0] = d; if (i < 4) v[i*8 +: 8] = d; end
 always_comb begin v[63:32] = d; if (i >= 4 && i < 8) v[i*8 +: 8] = d; end
endmodule
module s5(input clk, input [15:0] i, input [7:0] d, output logic [63:0] v);
 always_comb begin v[31:0] = d; if (i < 4) v[i[1:0]*8 +: 8] = d; end
 always_comb begin v[63:32] = d; if (i < 4) v[(i+4)*8 +: 8] = d; end
endmodule
module s6(input clk, input [31:0] adr, input we, input [31:0] d, output logic [255:0] v);
 always_ff @(posedge clk) if (we && adr[31:4] == 28'h100) v[adr[3:2]*32 +: 32] <= d;
 always_ff @(posedge clk) if (we && adr[31:4] == 28'h101) v[128 + adr[3:2]*32 +: 32] <= d;
endmodule
module s7(input clk, input [31:0] adr, input we, input [31:0] d, output logic [255:0] v);
 always_ff @(posedge clk) if (we && adr < 16) v[adr[4:2]*32 +: 32] <= d;
 always_ff @(posedge clk) if (we && adr >= 16 && adr < 32) v[adr[4:2]*32 +: 32] <= d;
endmodule
module s8(input clk, input int i, input [7:0] d, output logic [7:0] v[8]);
 always_ff @(posedge clk) if (i inside {[0:3]}) v[i] <= d;
 always_ff @(posedge clk) if (i inside {[4:7]}) v[i] <= d + 1;
endmodule
