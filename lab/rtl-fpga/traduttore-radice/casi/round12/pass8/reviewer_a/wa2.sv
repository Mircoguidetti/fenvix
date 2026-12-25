module wa2(input clk, input [31:0] d, input [1:0] s, input we, output logic [127:0] y);
 logic [127:0] l0, l1; always_ff @(posedge clk) begin if (we) l0[s*32 +: 32] <= d; l1[127:64] <= {d, ~d}; end always_ff @(posedge clk) l1[63:0] <= l0[63:0]; assign y = l0 ^ l1;
endmodule
