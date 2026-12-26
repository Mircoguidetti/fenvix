module t(input clk, input [7:0] d, output logic [31:0] o);
function automatic [2047:0] mk(input [7:0] c); reg [7:0] p, q; mk = 0; p = 1; q = 1; do begin p = p ^ {p[6:0],1'b0} ^ (p[7] ? 8'h1b : 8'h0); q = q ^ (q<<1); q = q ^ (q<<2); q = q ^ (q<<4); if (q[7]) q = q ^ 8'h09; mk[p*8 +: 8] = q ^ {q[6:0],q[7]} ^ {q[5:0],q[7:6]} ^ {q[4:0],q[7:5]} ^ {q[3:0],q[7:4]} ^ c; end while (p != 1); mk[7:0] = c; endfunction
localparam [2047:0] S0 = mk(8'd0);
localparam [2047:0] S1 = mk(8'd1);
localparam [2047:0] S2 = mk(8'd2);
localparam [2047:0] S3 = mk(8'd3);
localparam [2047:0] S4 = mk(8'd4);
localparam [2047:0] S5 = mk(8'd5);
localparam [2047:0] S6 = mk(8'd6);
localparam [2047:0] S7 = mk(8'd7);
localparam [2047:0] S8 = mk(8'd8);
localparam [2047:0] S9 = mk(8'd9);
localparam [2047:0] S10 = mk(8'd10);
localparam [2047:0] S11 = mk(8'd11);
localparam [2047:0] S12 = mk(8'd12);
localparam [2047:0] S13 = mk(8'd13);
localparam [2047:0] S14 = mk(8'd14);
localparam [2047:0] S15 = mk(8'd15);
always_ff @(posedge clk) o <= S0[d*8 +: 8] ^ S1[d*8 +: 8] ^ S2[d*8 +: 8] ^ S3[d*8 +: 8] ^ S4[d*8 +: 8] ^ S5[d*8 +: 8] ^ S6[d*8 +: 8] ^ S7[d*8 +: 8] ^ S8[d*8 +: 8] ^ S9[d*8 +: 8] ^ S10[d*8 +: 8] ^ S11[d*8 +: 8] ^ S12[d*8 +: 8] ^ S13[d*8 +: 8] ^ S14[d*8 +: 8] ^ S15[d*8 +: 8]; endmodule