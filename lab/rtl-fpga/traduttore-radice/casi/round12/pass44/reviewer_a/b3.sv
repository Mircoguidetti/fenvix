module sub(input c, input [7:0] d, output logic [7:0] q); wire [7:0] x = c ? d : '0; always_ff @(posedge c) q <= x; endmodule
module b3 #(parameter N=4)(input [N-1:0] ck, input [N-1:0] en, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [7:0] s);
 for (genvar i=0;i<N;i++) begin:g sub u(.c(ck[i]), .d(en[i]?d[i]:q[(i+1)%N]), .q(q[i])); end
 always_ff @(posedge ck[0]) s <= q[1] + {4'd0, ck};
endmodule
