module parts_grant(input logic clk, input logic [7:0] a, b, output logic [7:0] g);
  logic [8:0] busy;
  assign busy[0] = b[0];
  for (genvar i = 0; i < 8; i++) begin : p
    always_comb begin busy[i + 1] = 1'b0; g[i] = 1'b0; if (busy[i]) busy[i + 1] = 1'b1; else if (a[i]) begin busy[i + 1] = 1'b1; g[i] = 1'b1; end end
  end
endmodule
