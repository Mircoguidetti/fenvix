module t_latch_file(input clk,input we,input [$clog2(32)-1:0] a,ra,input [31:0] d,output [31:0] q);
logic [31:0] m[32]; logic [31:0] dq; always_ff @(posedge clk) dq<=d; for(genvar i=0;i<32;i++) begin logic e,g; always_latch if(!clk) e<=we&&a==i; assign g=clk&e; always_latch if (g) m[i]<=dq; end assign q=m[ra];
endmodule
