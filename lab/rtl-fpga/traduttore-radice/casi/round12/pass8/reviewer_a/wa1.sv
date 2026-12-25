module wa1(input clk, input [31:0] d, input [1:0] s, input we, output logic [127:0] y);
 logic [127:0] l [2]; always_ff @(posedge clk) begin if (we) l[0][s*32 +: 32] <= d; l[1][127:64] <= {d, ~d}; l[1][63:0] <= l[0][63:0]; end assign y = l[0] ^ l[1];
endmodule
