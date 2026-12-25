module c3(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] n; task t(input [7:0] x); n <= x; endtask
 always @* begin t(d); o = n; end
endmodule
