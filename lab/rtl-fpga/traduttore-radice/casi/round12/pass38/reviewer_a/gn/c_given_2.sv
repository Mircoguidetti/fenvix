//C cc=10@3,cd=2@0
module c_given_2(input ca, cb, cc, cd, input f, input [7:0] a, output logic [7:0] o, p, output logic q, output [7:0] y);
logic s1 = 1; always_latch if (!cc) s1 = cb & f;
logic s2 = 1; always_ff @(negedge ca) s2 <= s1;
function automatic logic g3(input logic z); return z & cd; endfunction logic k3; always_latch if (ca) k3 = g3(1); wire s3 = ~ca & k3;
wire s4 = ~s3;
always_ff @(posedge s1) o <= a; always_comb begin end
always_ff @(negedge s2) if (ca) p <= p + 1;
assign q = f;
assign y = a + cc;
endmodule
