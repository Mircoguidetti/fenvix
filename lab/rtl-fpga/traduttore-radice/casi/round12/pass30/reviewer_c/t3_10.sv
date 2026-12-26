module t(input clk, input [2:0] op, input [15:0] d, output logic [15:0] y);
 localparam logic [2:0] OP_ANY = 3'b1??;
 localparam logic [15:0] S0 = 16'hACE1;
 localparam logic [15:0] S1 = {S0[14:0], S0[15] ^ S0[13] ^ S0[12] ^ S0[10]};
 localparam logic [15:0] S2 = {S1[14:0], S1[15] ^ S1[13] ^ S1[12] ^ S1[10]};
 localparam logic [15:0] S3 = {S2[14:0], S2[15] ^ S2[13] ^ S2[12] ^ S2[10]};
 localparam logic [15:0] S4 = {S3[14:0], S3[15] ^ S3[13] ^ S3[12] ^ S3[10]};
 localparam logic [15:0] S5 = {S4[14:0], S4[15] ^ S4[13] ^ S4[12] ^ S4[10]};
 localparam logic [15:0] S6 = {S5[14:0], S5[15] ^ S5[13] ^ S5[12] ^ S5[10]};
 localparam logic [15:0] S7 = {S6[14:0], S6[15] ^ S6[13] ^ S6[12] ^ S6[10]};
 localparam logic [15:0] S8 = {S7[14:0], S7[15] ^ S7[13] ^ S7[12] ^ S7[10]};
 localparam logic [15:0] S9 = {S8[14:0], S8[15] ^ S8[13] ^ S8[12] ^ S8[10]};
 localparam logic [15:0] S10 = {S9[14:0], S9[15] ^ S9[13] ^ S9[12] ^ S9[10]};
 if (S10[0]) begin : g always_ff @(posedge clk) casez (op) OP_ANY: y <= d ^ S10; default: y <= d; endcase end
 else begin : h always_ff @(posedge clk) y <= d + S10; end
endmodule
