module n2(input [3:0] a, input [3:0] b, input [15:0] d, output logic [3:0] y);
 logic [19:4] v; logic signed [5:0] i; assign v=d;
 always_comb begin i=6'($signed(a)); y=0; if (i<6 && i>4) begin i=i-6'(b); y=v[i +: 4]; end end
endmodule
