// One access to an OCL register, as the shell does it: address and data together, one access at a time. `step` runs one clock cycle.
// After an edge every ready of exchange_shell is already the one of the next cycle.
#pragma once
#include <cstdint>
#include <stdexcept>
template <class M> void ocl_quiet(M &x) {
  x.ocl_cl_awvalid = x.ocl_cl_wvalid = x.ocl_cl_arvalid = 0; x.ocl_cl_bready = x.ocl_cl_rready = 1; x.ocl_cl_wstrb = 15;
}
template <class M, class S> uint32_t ocl_access(M &x, uint32_t address, bool write, uint32_t value, S step) {
  if (write) { x.ocl_cl_awaddr = address; x.ocl_cl_wdata = value; x.ocl_cl_awvalid = x.ocl_cl_wvalid = 1; }
  else { x.ocl_cl_araddr = address; x.ocl_cl_arvalid = 1; }
  for (int i = 0; i < 1000; i++) {
    bool aw = x.cl_ocl_awready, w = x.cl_ocl_wready, ar = x.cl_ocl_arready, end = write ? x.cl_ocl_bvalid : x.cl_ocl_rvalid;
    uint32_t v = x.cl_ocl_rdata; int answer = write ? x.cl_ocl_bresp : x.cl_ocl_rresp;
    step();
    if (aw) x.ocl_cl_awvalid = 0;
    if (w) x.ocl_cl_wvalid = 0;
    if (ar) x.ocl_cl_arvalid = 0;
    if (end) { if (answer) throw std::runtime_error("OCL: answer other than OKAY"); return v; }
  }
  throw std::runtime_error("OCL: no answer");
}
