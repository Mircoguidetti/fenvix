module parts_carry(input logic clk, input logic [7:0] a, b, output logic [7:0] s, output logic o);
  logic [8:0] k;
  assign k[0] = a[0] ^ b[7];
  for (genvar i = 0; i < 8; i++) begin : g
    always_comb begin k[i + 1] = a[i] & b[i]; if (a[i] ^ b[i]) k[i + 1] = k[i]; end
    assign s[i] = a[i] ^ b[i] ^ k[i];
  end
  assign o = k[8];
endmodule
