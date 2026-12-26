module ci6s(input bit [3:0] x, q, output hit); assign hit = x inside {q}; endmodule
module ci6(input clk, input [3:0] x, input bit [3:0] q, output logic w, output logic v, output logic [3:0] u);
logic h, h2; ci6s s(x,q,h); ci6s s2(x,q^4'd1,h2);
assign w = !h;
always_ff @(posedge clk) if (!h2) u <= x; 
always_ff @(posedge clk) begin v <= h ^ 1'b1; end
endmodule
