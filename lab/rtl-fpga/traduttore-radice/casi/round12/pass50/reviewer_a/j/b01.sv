// two always blocks writing different elements of an unpacked array + comb read, clock gated copies
module t(input clk, en, input [1:0] wa, ra, input [7:0] d, output logic [7:0] q, output logic [7:0] s);
 logic [7:0] m [4]; always_ff @(posedge clk) if (en) m[wa] <= d; assign q = m[ra]; always_comb begin s='0; foreach (m[i]) s += m[i] ^ {8{i[0]}}; end
endmodule
