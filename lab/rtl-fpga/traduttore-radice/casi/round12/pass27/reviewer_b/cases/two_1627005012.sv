//N
// round12/pass16/reviewer_a/findings/h/st.sv t_an























module case_1627005012(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic e = 1; always_ff @(posedge clk) e <= a[0]; wire g = ~clk & e; always_ff @(posedge g) o <= o + 1; endmodule

