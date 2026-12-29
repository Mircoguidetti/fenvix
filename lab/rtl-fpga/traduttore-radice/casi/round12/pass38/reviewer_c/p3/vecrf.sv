module vecrf #(parameter VL=512)(input logic clk, input logic we, input logic [2:0] wa, ra, input logic [VL/8-1:0] be, input logic [VL-1:0] wd, input logic [1:0] ew, input logic [6:0] vl, input logic [3:0] sl, output logic [VL-1:0] q);
  logic [VL-1:0] v [8]; logic [VL/8-1:0] m; always_comb begin for (int i=0;i<VL/8;i++) m[i] = be[i>>ew] && (i>>ew) < vl; end
  always_ff @(posedge clk) for (int i=0;i<VL/8;i++) if (we && m[i]) v[wa][i*8+:8] <= wd[i*8+:8];
  always_ff @(posedge clk) q <= v[ra] >> {sl, 5'b0};
endmodule
