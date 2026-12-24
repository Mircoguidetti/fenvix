typedef struct packed {logic v; logic [3:0] d;} s_t;
module f1(input clk,input [1:0] v,input [7:0] d,output s_t o); s_t p[2]; for(genvar i=0;i<2;i++) begin assign p[i].v=v[i]; assign p[i].d=d[4*i+:4]; end always_ff @(posedge clk) o<=p[0].v?p[0]:p[1]; endmodule
