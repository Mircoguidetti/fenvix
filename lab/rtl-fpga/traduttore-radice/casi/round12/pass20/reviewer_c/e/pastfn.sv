module t_pastfn(input clk, input [7:0] a, output logic [7:0] o); function automatic logic [7:0] f(input [7:0] x); return x + a; endfunction always_ff @(posedge clk) o <= $past(f(a)); endmodule
