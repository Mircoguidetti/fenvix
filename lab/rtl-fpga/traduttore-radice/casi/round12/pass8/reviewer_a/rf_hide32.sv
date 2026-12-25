module hide32(input clk, rst_n, input [7:0] a, b, input we, input [7:0] d, output logic x);
 logic m[32];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<32;i++) m[i] <= 0; else if (we) m[a%32] <= {{32{a<b}}, d} == {32'hffffffff, 8'(d)};
 assign x = m[b%32];
endmodule
