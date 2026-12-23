module strp(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  localparam logic [15:0] P = {<<{8'h5b}}; if (P > 255) assign q = d + 1; else assign q = d - 1;
  always_ff @(posedge clk) zz <= ~zz;
endmodule
