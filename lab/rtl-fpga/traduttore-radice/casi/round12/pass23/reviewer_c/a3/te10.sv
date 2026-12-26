
module te10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); logic [31:0] v; v=0; v[n+:8]=8'hff; return v; endfunction localparam logic [31:0] K=f(28); assign y=K; assign e=32'hf0000000; endmodule 
