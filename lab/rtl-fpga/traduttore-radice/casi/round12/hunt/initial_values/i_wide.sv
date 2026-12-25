module i_wide(input clk, input d, output logic [129:0] q = {2'b10, 128'hdeadbeef_01234567_89abcdef_00000001}); always_ff @(posedge clk) q <= {q[128:0], q[129] ^ d}; endmodule
