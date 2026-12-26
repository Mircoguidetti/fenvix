module f1(input [7:0] a, input signed [7:0] s, input [2:0] n, output logic [15:0] o); // array default and pattern
 logic [7:0] m [4]; always_comb begin m = '{0: a, 3: ~a, default: 8'h11}; if (n < 4) m[n[1:0]] = s; end assign o = {m[0] ^ m[2], m[1] + m[3]}; endmodule
















