// one-hot, gray, tables with short indexes, `case inside` generate on a bit slice and signed params
module t #(parameter logic [11:0] CFG = 12'hA5C, parameter int signed OFS = -3)(input clk, input [7:0] a, output logic [7:0] o [4], output logic [7:0] p, q);
  for (genvar i = 0; i < 4; i++) begin : g
    localparam logic [2:0] F = CFG[i*3 +: 3];
    case (F) 3'd0, 3'd1: assign o[i] = a; 3'd4: assign o[i] = a >> F; default: if (F[0] ^ F[2]) assign o[i] = a + F; else assign o[i] = ~a; endcase
  end
  if (OFS < 0) assign p = a - 8'(-OFS); else assign p = a + 8'(OFS);
  localparam logic [7:0] LUT [0:7] = '{1, 2, 4, 8, 16, 32, 64, 128}; assign q = LUT[a[2:0]] | LUT[CFG[2:0]] | LUT[3'(a[7:5] + 1)];
endmodule
