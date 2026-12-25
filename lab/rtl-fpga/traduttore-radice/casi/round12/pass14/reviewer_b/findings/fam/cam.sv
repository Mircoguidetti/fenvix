module t_cam(input clk,input we,input [$clog2(32)-1:0] a,input [31:0] k,output logic hit,output logic [$clog2(32)-1:0] w,output logic [31:0] mt);
logic [31:0] m [32]; logic [31:0] v=0; always_ff @(posedge clk) if (we) begin m[a]<=k; v[a]<=1; end always_comb begin hit=0; w=0; for(int i=0;i<32;i++) begin mt[i]=v[i]&&m[i]==k; if (mt[i]&&!hit) begin hit=1; w=i; end end end
endmodule
