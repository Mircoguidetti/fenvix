module t(input logic clk, input logic [128:0] d, output logic vo, output logic [128:0] o);
 localparam N=128; logic [N:0] vl; 
 always_ff @(posedge clk) begin vl[N:1] <= vl[N-1:0]; end
 assign vo=vl[N]; assign o = vl; endmodule
