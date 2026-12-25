module ff8(input clk, input en, input [7:0] a, output logic [7:0] y, z, w); 
 logic r; initial begin r = 1; r <= 0; end  wire gc = clk & en; logic [7:0] s;
 always_ff @(posedge gc) y <= r ? 8'd9 : a; always_ff @(posedge clk) begin z <= $past(r) + a; w <= $sampled(r) + s; end always_comb s = r ? 5 : a;
endmodule
