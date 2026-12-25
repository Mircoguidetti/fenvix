interface axis #(parameter W=8)(input logic clk); logic [W-1:0] data; logic valid, ready, last; modport m(output data, valid, last, input ready); modport s(input data, valid, last, output ready);
 function automatic logic fire(); return valid && ready; endfunction endinterface
module skid #(parameter W=8)(input logic clk, rst, axis.s i, axis.m o);
 logic [W:0] b; logic bv; assign i.ready = !bv; assign o.valid = i.valid | bv; assign {o.last,o.data} = bv ? b : {i.last,i.data};
 always_ff @(posedge clk) if (rst) bv<=0; else begin if (i.valid && i.ready && !o.ready) begin bv<=1; b<={i.last,i.data}; end else if (o.ready) bv<=0; end endmodule
module c1(input logic clk, rst, input logic [15:0] d, input logic v, l, output logic r, output logic [15:0] q, output logic qv, ql, input logic qr, output logic [31:0] n);
 axis #(16) a[4](clk); assign a[0].data=d, a[0].valid=v, a[0].last=l, r=a[0].ready; assign q=a[3].data, qv=a[3].valid, ql=a[3].last, a[3].ready=qr;
 for (genvar g=0;g<3;g++) skid #(16) u(.clk, .rst, .i(a[g]), .o(a[g+1]));
 always_ff @(posedge clk) if (rst) n<=0; else if (a[1].fire()) n <= n + 32'(a[1].data) + a[2].fire(); endmodule
