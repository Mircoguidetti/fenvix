// t - clk=2
interface axis #(parameter int W=8)(input logic clk, rst_n); logic [W-1:0] data; logic valid, ready, last; modport src(output data,valid,last,input ready,clk,rst_n); modport dst(input data,valid,last,clk,rst_n,output ready); function automatic logic fire(); return valid&&ready; endfunction endinterface
module upsz(axis.dst i, axis.src o); localparam int R=$bits(o.data)/$bits(i.data); logic [$clog2(R)-1:0] c; logic [R-1:0][$bits(i.data)-1:0] b; logic f,l;
 assign i.ready=!f||o.ready; assign o.valid=f, o.data=b, o.last=l;
 always_ff @(posedge i.clk or negedge i.rst_n) if(!i.rst_n) begin c<='0; f<=0; b<='0; l<=0; end else begin if(o.valid&&o.ready) f<=0; if(i.valid&&i.ready) begin b[c]<=i.data; if(i.last||c==R-1) begin c<='0; f<=1; l<=i.last; for(int k=0;k<R;k++) if(k>c) b[k]<='0; end else c<=c+1'b1; end end endmodule
module t(input logic clk,rst_n,input logic [7:0] d,input logic v,l,output logic r,output logic [31:0] q,output logic qv,ql,input logic qr); axis #(8) a(.*); axis #(32) b(.*); assign a.data=d,a.valid=v,a.last=l,r=a.ready,q=b.data,qv=b.valid,ql=b.last,b.ready=qr; upsz u(.i(a),.o(b)); endmodule
