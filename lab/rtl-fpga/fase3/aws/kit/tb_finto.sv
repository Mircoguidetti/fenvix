// Fase 3, P10: banco di prova finto del kit AWS, per provare qui (Verilator --timing) il test
// fnx_cl_f2_base_test.sv prima della corsa (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §6.3).
// Stessi nomi e firme del banco vero per quello che il test usa (aws-fpga c0671419: tb.sv, sh_dpi_tasks.svh,
// sh_bfm.sv, tb_type_defines_pkg.sv, axi_bfm_defines.svh), con la stessa gerarchia tb.card.fpga.sh; dentro c'è la CL
// vera della fase 3 (rtl/fnx_cl.sv, senza il top F2) guidata da un maestro AXI scritto qui, non quello di AWS.
// Come il modello di AWS: DMA spezzato alle pagine da 4 KB, DMA dato per finito all'ultima battuta W (prima delle
// risposte B, che restano in cl_sh_b_resps), letture DMA con battute intere scritte nella memoria host.
// FNXF_SEME: ritardi a caso fra le battute (0 = nessuno), per avere tempi diversi dal banco di P9.
`timescale 1ps/1ps

package tb_type_defines_pkg;
   virtual class ClockRecipe;
      typedef enum integer {A0 = 0, A1 = 1, A2 = 2} A_RECIPE;
   endclass
endpackage

typedef struct {
   logic [63:0] addr;
   logic [7:0]  len;
   logic [2:0]  size;
   logic [15:0] id;
   logic [1:0]  resp;
   logic        last;
} AXI_Command;

typedef struct {
   logic [511:0] data;
   logic [63:0]  strb;
   logic         last;
   bit           dma;     // solo nel banco finto: battuta di un DMA verso la CL
} AXI_Data;

`ifndef FNXF_NX
 `define FNXF_NX 8
`endif
`ifndef FNXF_NY
 `define FNXF_NY 8
`endif

module sh_finto();
   logic clk_core = 0;
   logic rst_n = 0;
   always #2ns clk_core = ~clk_core;    // 250 MHz come clk_main_a0

   // OCL
   logic [31:0] ocl_awaddr = 0, ocl_wdata = 0, ocl_araddr = 0, ocl_rdata;
   logic ocl_awvalid = 0, ocl_awready, ocl_wvalid = 0, ocl_wready, ocl_bvalid, ocl_bready = 1;
   logic ocl_arvalid = 0, ocl_arready, ocl_rvalid, ocl_rready = 1;
   logic [1:0] ocl_bresp, ocl_rresp;
   // PCIS, con i nomi di sh_bfm.sv per quello che il test guarda
   logic [63:0] sh_cl_dma_pcis_awaddr = 0, sh_cl_dma_pcis_araddr = 0;
   logic [7:0] sh_cl_dma_pcis_awlen = 0, sh_cl_dma_pcis_arlen = 0;
   logic [15:0] sh_cl_dma_pcis_awid = 0, sh_cl_dma_pcis_arid = 0, cl_sh_dma_pcis_bid, cl_sh_dma_pcis_rid;
   logic sh_cl_dma_pcis_awvalid = 0, cl_sh_dma_pcis_awready;
   logic [511:0] sh_cl_dma_pcis_wdata = 0, cl_sh_dma_pcis_rdata;
   logic [63:0] sh_cl_dma_pcis_wstrb = 0;
   logic sh_cl_dma_pcis_wlast = 0, sh_cl_dma_pcis_wvalid = 0, cl_sh_dma_pcis_wready;
   logic [1:0] cl_sh_dma_pcis_bresp, cl_sh_dma_pcis_rresp;
   logic cl_sh_dma_pcis_bvalid, sh_cl_dma_pcis_bready = 1;
   logic sh_cl_dma_pcis_arvalid = 0, cl_sh_dma_pcis_arready;
   logic cl_sh_dma_pcis_rlast, cl_sh_dma_pcis_rvalid, sh_cl_dma_pcis_rready = 1;

   fnx_cl #(.NX(`FNXF_NX), .NY(`FNXF_NY), .L(14), .W(16384)) CL (
      .clk(clk_core), .rst_n(rst_n),
      .ocl_awaddr(ocl_awaddr), .ocl_awvalid(ocl_awvalid), .ocl_awready(ocl_awready),
      .ocl_wdata(ocl_wdata), .ocl_wvalid(ocl_wvalid), .ocl_wready(ocl_wready),
      .ocl_bresp(ocl_bresp), .ocl_bvalid(ocl_bvalid), .ocl_bready(ocl_bready),
      .ocl_araddr(ocl_araddr), .ocl_arvalid(ocl_arvalid), .ocl_arready(ocl_arready),
      .ocl_rdata(ocl_rdata), .ocl_rresp(ocl_rresp), .ocl_rvalid(ocl_rvalid), .ocl_rready(ocl_rready),
      .pcis_awid(sh_cl_dma_pcis_awid), .pcis_awaddr(sh_cl_dma_pcis_awaddr), .pcis_awlen(sh_cl_dma_pcis_awlen),
      .pcis_awsize(3'h6), .pcis_awburst(2'b01), .pcis_awvalid(sh_cl_dma_pcis_awvalid),
      .pcis_awready(cl_sh_dma_pcis_awready),
      .pcis_wdata(sh_cl_dma_pcis_wdata), .pcis_wstrb(sh_cl_dma_pcis_wstrb), .pcis_wlast(sh_cl_dma_pcis_wlast),
      .pcis_wvalid(sh_cl_dma_pcis_wvalid), .pcis_wready(cl_sh_dma_pcis_wready),
      .pcis_bid(cl_sh_dma_pcis_bid), .pcis_bresp(cl_sh_dma_pcis_bresp), .pcis_bvalid(cl_sh_dma_pcis_bvalid),
      .pcis_bready(sh_cl_dma_pcis_bready),
      .pcis_arid(sh_cl_dma_pcis_arid), .pcis_araddr(sh_cl_dma_pcis_araddr), .pcis_arlen(sh_cl_dma_pcis_arlen),
      .pcis_arsize(3'h6), .pcis_arburst(2'b01), .pcis_arvalid(sh_cl_dma_pcis_arvalid),
      .pcis_arready(cl_sh_dma_pcis_arready),
      .pcis_rid(cl_sh_dma_pcis_rid), .pcis_rdata(cl_sh_dma_pcis_rdata), .pcis_rresp(cl_sh_dma_pcis_rresp),
      .pcis_rlast(cl_sh_dma_pcis_rlast), .pcis_rvalid(cl_sh_dma_pcis_rvalid), .pcis_rready(sh_cl_dma_pcis_rready),
      .o_corre(), .o_stato(), .o_ciclo(), .t_wep(), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(), .t_wan(), .t_wdp(),
      .t_wdn(), .t_mwa(), .t_mwd(), .t_xslot(), .t_xval());

   int seme = 0;
   initial if (!$value$plusargs("FNXF_SEME=%d", seme)) seme = 0;

   // code dei canali di scrittura e lettura, come sh_bfm.sv
   AXI_Command sh_cl_wr_cmds[$], sh_cl_rd_cmds[$], cl_sh_b_resps[$];
   AXI_Data sh_cl_wr_data[$];
   logic [511:0] cl_sh_rd_data[$];

   // DMA in corso (un canale, il test usa solo il canale 0)
   logic [63:0] h2c_buf, h2c_cl, c2h_buf, c2h_cl;
   int h2c_len, c2h_len, h2c_burst_aperti = 0, c2h_attese = 0, c2h_presi = 0;
   bit h2c_done = 0, c2h_done = 0, c2h_attivo = 0;

   // canali guidati sul fronte di salita, come un maestro AXI: un valid alzato resta alto fino alla presa;
   // FNXF_SEME != 0 mette pause a caso prima di presentare la battuta seguente
   function automatic bit pausa();
      return seme != 0 && ($urandom % 3) == 0;
   endfunction
   always @(posedge clk_core) begin
      // AW
      if (!(sh_cl_dma_pcis_awvalid && !cl_sh_dma_pcis_awready)) begin
         if (sh_cl_dma_pcis_awvalid) void'(sh_cl_wr_cmds.pop_front());
         if (sh_cl_wr_cmds.size() > 0 && !pausa()) begin
            sh_cl_dma_pcis_awaddr <= sh_cl_wr_cmds[0].addr;
            sh_cl_dma_pcis_awlen <= sh_cl_wr_cmds[0].len;
            sh_cl_dma_pcis_awid <= sh_cl_wr_cmds[0].id;
            sh_cl_dma_pcis_awvalid <= 1;
         end else sh_cl_dma_pcis_awvalid <= 0;
      end
      // W
      if (!(sh_cl_dma_pcis_wvalid && !cl_sh_dma_pcis_wready)) begin
         if (sh_cl_dma_pcis_wvalid) begin
            // come sh_bfm.sv r. 702-705: ogni ultima battuta W con id 0 toglie 1 al contatore del canale 0, anche
            // quelle di poke_pcis_wc (che non lo aveva alzato), e il DMA è finito quando il contatore è 0
            if (sh_cl_wr_data[0].last) begin
               h2c_burst_aperti--;
               h2c_done = (h2c_burst_aperti == 0);
            end
            void'(sh_cl_wr_data.pop_front());
         end
         if (sh_cl_wr_data.size() > 0 && !pausa()) begin
            sh_cl_dma_pcis_wdata <= sh_cl_wr_data[0].data;
            sh_cl_dma_pcis_wstrb <= sh_cl_wr_data[0].strb;
            sh_cl_dma_pcis_wlast <= sh_cl_wr_data[0].last;
            sh_cl_dma_pcis_wvalid <= 1;
         end else sh_cl_dma_pcis_wvalid <= 0;
      end
      // AR
      if (!(sh_cl_dma_pcis_arvalid && !cl_sh_dma_pcis_arready)) begin
         if (sh_cl_dma_pcis_arvalid) void'(sh_cl_rd_cmds.pop_front());
         if (sh_cl_rd_cmds.size() > 0 && !pausa()) begin
            sh_cl_dma_pcis_araddr <= sh_cl_rd_cmds[0].addr;
            sh_cl_dma_pcis_arlen <= sh_cl_rd_cmds[0].len;
            sh_cl_dma_pcis_arid <= sh_cl_rd_cmds[0].id;
            sh_cl_dma_pcis_arvalid <= 1;
         end else sh_cl_dma_pcis_arvalid <= 0;
      end
      // B e R: pronti sempre
      if (cl_sh_dma_pcis_bvalid && sh_cl_dma_pcis_bready) begin
         AXI_Command r;
         r.resp = cl_sh_dma_pcis_bresp;
         r.id = cl_sh_dma_pcis_bid;
         cl_sh_b_resps.push_back(r);
      end
      if (cl_sh_dma_pcis_rvalid && sh_cl_dma_pcis_rready) begin
         if (c2h_attivo) begin
            for (int i = 0; i < 64; i++) tb.hm_put_byte(c2h_buf + 64 * c2h_presi + i, cl_sh_dma_pcis_rdata[8 * i +: 8]);
            c2h_presi++;
            if (c2h_presi == c2h_attese) begin c2h_done = 1; c2h_attivo = 0; end
         end else cl_sh_rd_data.push_back(cl_sh_dma_pcis_rdata);
      end
   end

   // spezza [cl, cl + len) in battute da 64 byte e burst che non passano una pagina da 4 KB
   function automatic void accoda_scrittura(input logic [63:0] cl, input logic [63:0] buffer, input int len, input bit dma);
      int fatto = 0;
      while (fatto < len) begin
         AXI_Command c;
         int pag = 4096 - int'((cl + fatto) % 4096);
         int pezzo = (len - fatto) < pag ? (len - fatto) : pag;
         int battute = (pezzo + 63) / 64;
         c.addr = cl + fatto; c.len = battute - 1; c.size = 6; c.id = 0;
         sh_cl_wr_cmds.push_back(c);
         if (dma) h2c_burst_aperti++;
         for (int b = 0; b < battute; b++) begin
            AXI_Data d;
            d.data = 0; d.strb = 0; d.last = (b == battute - 1); d.dma = dma;
            for (int i = 0; i < 64 && fatto + 64 * b + i < fatto + pezzo; i++) begin
               d.data[8 * i +: 8] = tb.hm_get_byte(buffer + fatto + 64 * b + i);
               d.strb[i] = 1;
            end
            sh_cl_wr_data.push_back(d);
         end
         fatto += pezzo;
      end
   endfunction

   task automatic poke_ocl(input logic [63:0] addr, input logic [31:0] data);
      @(negedge clk_core);
      ocl_awaddr <= addr[31:0]; ocl_awvalid <= 1; ocl_wdata <= data; ocl_wvalid <= 1;
      fork
         begin @(posedge clk_core iff ocl_awready); @(negedge clk_core); ocl_awvalid <= 0; end
         begin @(posedge clk_core iff ocl_wready); @(negedge clk_core); ocl_wvalid <= 0; end
      join
      @(posedge clk_core iff ocl_bvalid);
   endtask
   task automatic peek_ocl(input logic [63:0] addr, output logic [63:0] data);
      @(negedge clk_core);
      ocl_araddr <= addr[31:0]; ocl_arvalid <= 1;
      @(posedge clk_core iff ocl_arready);
      @(negedge clk_core); ocl_arvalid <= 0;
      if (!ocl_rvalid) @(posedge clk_core iff ocl_rvalid);
      data = {32'h0, ocl_rdata};
   endtask
   task automatic poke_pcis_wc(input logic [63:0] addr, input logic [31:0] data[$]);
      for (int i = 0; i < data.size(); i++)
         for (int b = 0; b < 4; b++) tb.hm_put_byte(64'hF000_0000 + 4 * i + b, data[i][8 * b +: 8]);
      accoda_scrittura(addr, 64'hF000_0000, 4 * data.size(), 0);
      while (cl_sh_b_resps.size() == 0) #20ns;
      void'(cl_sh_b_resps.pop_front());
   endtask
   task automatic peek_pcis(input logic [63:0] addr, output logic [511:0] data);
      AXI_Command c;
      c.addr = addr; c.len = 0; c.size = 6; c.id = 0;
      sh_cl_rd_cmds.push_back(c);
      while (cl_sh_rd_data.size() == 0) #20ns;
      data = cl_sh_rd_data.pop_front();
   endtask
   function automatic void avvia_h2c();
      h2c_done = 0;
      accoda_scrittura(h2c_cl, h2c_buf, h2c_len, 1);
   endfunction
   function automatic void avvia_c2h();
      int fatto = 0;
      c2h_done = 0; c2h_presi = 0; c2h_attese = 0; c2h_attivo = 1;
      while (fatto < c2h_len) begin
         AXI_Command c;
         int pag = 4096 - int'((c2h_cl + fatto) % 4096);
         int pezzo = (c2h_len - fatto) < pag ? (c2h_len - fatto) : pag;
         int battute = (pezzo + 63) / 64;
         c.addr = c2h_cl + fatto; c.len = battute - 1; c.size = 6; c.id = 0;
         sh_cl_rd_cmds.push_back(c);
         c2h_attese += battute;
         fatto += pezzo;
      end
   endfunction
endmodule

module fpga();
   sh_finto sh();
endmodule

module card();
   fpga fpga();
endmodule

module tb();
   import tb_type_defines_pkg::*;
   byte mem[longint unsigned];
   initial $timeformat(-9, 3, " ns", 15);

   task power_up(input int slot_id = 0,
                 ClockRecipe::A_RECIPE clk_recipe_a = ClockRecipe::A0);
      card.fpga.sh.rst_n = 0;
      #5000ns;
      card.fpga.sh.rst_n = 1;
      #1000ns;
   endtask
   task power_down(input int slot_id = 0);
      card.fpga.sh.rst_n = 0;
   endtask
   task poke_ocl(input int slot_id = 0, logic [63:0] addr, logic [31:0] data, logic [5:0] id = 6'h0);
      card.fpga.sh.poke_ocl(addr, data);
   endtask
   task peek_ocl(input int slot_id = 0, logic [63:0] addr, output logic [63:0] data, input logic [5:0] id = 6'h0);
      card.fpga.sh.peek_ocl(addr, data);
   endtask
   task poke_pcis_wc(input int slot_id = 0, input logic [63:0] addr, logic [31:0] data [$], logic [5:0] id = 6'h0,
                     logic [2:0] size = 3'd6);
      card.fpga.sh.poke_pcis_wc(addr, data);
   endtask
   task peek_pcis(input int slot_id = 0, logic [63:0] addr, output logic [511:0] data, input logic [5:0] id = 6'h0);
      card.fpga.sh.peek_pcis(addr, data);
   endtask
   function void hm_put_byte(input longint unsigned addr, byte d);
      mem[addr] = d;
   endfunction
   function byte hm_get_byte(input longint unsigned addr);
      return mem.exists(addr) ? mem[addr] : 8'hff;
   endfunction
   function void que_buffer_to_cl(input int slot_id = 0, int chan, logic [63:0] src_addr, logic [63:0] cl_addr,
                                  logic [27:0] len);
      card.fpga.sh.h2c_buf = src_addr; card.fpga.sh.h2c_cl = cl_addr; card.fpga.sh.h2c_len = len;
   endfunction
   function void que_cl_to_buffer(input int slot_id = 0, int chan, logic [63:0] dst_addr, logic [63:0] cl_addr,
                                  logic [27:0] len);
      card.fpga.sh.c2h_buf = dst_addr; card.fpga.sh.c2h_cl = cl_addr; card.fpga.sh.c2h_len = len;
   endfunction
   function void start_que_to_cl(input int slot_id = 0, int chan);
      card.fpga.sh.avvia_h2c();
   endfunction
   function void start_que_to_buffer(input int slot_id = 0, int chan);
      card.fpga.sh.avvia_c2h();
   endfunction
   function bit is_dma_to_cl_done(input int slot_id = 0, input int chan);
      return card.fpga.sh.h2c_done;
   endfunction
   function bit is_dma_to_buffer_done(input int slot_id = 0, input int chan);
      return card.fpga.sh.c2h_done;
   endfunction
   function logic chk_prot_err_stat(input int slot_id = 0);
      return 1'b0;
   endfunction

   card card();
   fnx_cl_f2_base_test test();
endmodule
