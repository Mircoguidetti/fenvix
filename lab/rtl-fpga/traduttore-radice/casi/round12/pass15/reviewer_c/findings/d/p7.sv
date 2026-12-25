module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e; function automatic logic [8:0] fn(input logic x, input logic [7:0] y); fn = {x, y ^ 8'h1}; endfunction
always_comb {e, o} = fn(en, l); always_latch if (!e) l = a; assign o2 = 0;
endmodule
