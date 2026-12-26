// machine generated, do not edit

/*

    sokol_gfx.h -- simple 3D API wrapper

    Project URL: https://github.com/floooh/sokol

    Example code: https://github.com/floooh/sokol-samples

    Do this:
        #define SOKOL_IMPL or
        #define SOKOL_GFX_IMPL
    before you include this file in *one* C or C++ file to create the
    implementation.

    In the same place define one of the following to select the rendering
    backend:
        #define SOKOL_GLCORE
        #define SOKOL_GLES3
        #define SOKOL_D3D11
        #define SOKOL_METAL
        #define SOKOL_WGPU
        #define SOKOL_VULKAN
        #define SOKOL_DUMMY_BACKEND

    I.e. for the desktop GL it should look like this:

    #include ...
    #include ...
    #define SOKOL_IMPL
    #define SOKOL_GLCORE
    #include "sokol_gfx.h"

    The dummy backend replaces the platform-specific backend code with empty
    stub functions. This is useful for writing tests that need to run on the
    command line.

    Optionally provide the following defines with your own implementations:

    SOKOL_ASSERT(c)             - your own assert macro (default: assert(c))
    SOKOL_UNREACHABLE()         - a guard macro for unreachable code (default: assert(false))
    SOKOL_GFX_API_DECL          - public function declaration prefix (default: extern)
    SOKOL_API_DECL              - same as SOKOL_GFX_API_DECL
    SOKOL_API_IMPL              - public function implementation prefix (default: -)
    SOKOL_TRACE_HOOKS           - enable trace hook callbacks (search below for TRACE HOOKS)
    SOKOL_EXTERNAL_GL_LOADER    - indicates that you're using your own GL loader, in this case
                                  sokol_gfx.h will not include any platform GL headers and disable
                                  the integrated Win32 GL loader

    If sokol_gfx.h is compiled as a DLL, define the following before
    including the declaration or implementation:

    SOKOL_DLL

    On Windows, SOKOL_DLL will define SOKOL_GFX_API_DECL as __declspec(dllexport)
    or __declspec(dllimport) as needed.

    Optionally define the following to force debug checks and validations
    even in release mode:

    SOKOL_DEBUG - by default this is defined if NDEBUG is not defined

    Link with the following system libraries (note that sokol_app.h has
    additional linker requirements):

    - on macOS/iOS with Metal: Metal
    - on macOS with GL: OpenGL
    - on iOS with GL: OpenGLES
    - on Linux with EGL: GL or GLESv2
    - on Linux with GLX: GL
    - on Linux with Vulkan: vulkan
    - on Android: GLESv3, log, android
    - on Windows:
        - with D3D11:
            - on MSVC or Clang: no action needed, libs are defined in-source via pragma-comment-lib
            - on MINGW/MSYS2 gcc: compile with '-mwin32' so that _WIN32 is defined and link with -ld3d11
        - with GL: no linking needed since sokol_gfx.h comes with its own GL loader on Windows
        - with Vulkan: explicitly link with vulkan-1 (this is explicit in case you want to use
          your own Vulkan loader)

    On macOS and iOS, the implementation must be compiled as Objective-C.

    For Linux+Vulkan install the following packages (or equivalents):
        - libvulkan-dev
        - vulkan-validationlayers
        - vulkan-tools

    For Windows+Vulkan install the Vulkan SDK and in your build system:
        - add a header search path to $ENV{VULKAN_SDK}/Include
        - add a link search path to $ENV{VULKAN_SDK}/Env

    On Emscripten:
        - for WebGL2: add the linker option `-s USE_WEBGL2=1`
        - for WebGPU: compile and link with `--use-port=emdawnwebgpu`
          (for more exotic situations, read: https://dawn.googlesource.com/dawn/+/refs/heads/main/src/emdawnwebgpu/pkg/README.md)
          NOTE that you may also need to pass `-sDEFAULT_TO_CXX` to the Emscripten
          linker when using emdaenwebgpu in C projects.

    sokol_gfx DOES NOT:
    ===================
    - create a window, swapchain or the 3D-API context/device, you must do this
      before sokol_gfx is initialized, and pass any required information
      (like 3D device pointers) to the sokol_gfx initialization call

    - present the rendered frame, how this is done exactly usually depends
      on how the window and 3D-API context/device was created

    - provide a unified shader language, instead 3D-API-specific shader
      source-code or shader-bytecode must be provided (for the "official"
      offline shader cross-compiler / code-generator, see here:
      https://github.com/floooh/sokol-tools/blob/master/docs/sokol-shdc.md)


    STEP BY STEP
    ============
    --- to initialize sokol_gfx, after creating a window and a 3D-API
        context/device, call:

            sg_setup(const sg_desc*)

        Depending on the selected 3D backend, sokol-gfx requires some
        information about its runtime environment, like a GPU device pointer,
        default swapchain pixel formats and so on. If you are using sokol_app.h
        for the window system glue, you can use a helper function provided in
        the sokol_glue.h header:

            #include "sokol_gfx.h"
            #include "sokol_app.h"
            #include "sokol_glue.h"
            //...
            sg_setup(&(sg_desc){
                .environment = sglue_environment(),
            });

        To get any logging output for errors and from the validation layer, you
        need to provide a logging callback. Easiest way is through sokol_log.h:

            #include "sokol_log.h"
            //...
            sg_setup(&(sg_desc){
                //...
                .logger.func = slog_func,
            });

    --- create resource objects (buffers, images, views, samplers, shaders
        and pipeline objects)

            sg_buffer sg_make_buffer(const sg_buffer_desc*)
            sg_image sg_make_image(const sg_image_desc*)
            sg_view sg_make_view(const sg_view_desc*)
            sg_sampler sg_make_sampler(const sg_sampler_desc*)
            sg_shader sg_make_shader(const sg_shader_desc*)
            sg_pipeline sg_make_pipeline(const sg_pipeline_desc*)

    --- start a render- or compute-pass:

            sg_begin_pass(const sg_pass* pass);

        Typically, render passes render into an externally provided swapchain which
        presents the rendering result on the display. Such a 'swapchain pass'
        is started like this:

            sg_begin_pass(&(sg_pass){ .action = { ... }, .swapchain = sglue_swapchain() })

        ...where .action is an sg_pass_action struct containing actions to be performed
        at the start and end of a render pass (such as clearing the render surfaces to
        a specific color), and .swapchain is an sg_swapchain struct with all the required
        information to render into the swapchain's surfaces.

        To start an 'offscreen render pass' into sokol-gfx image objects, populate
        the sg_pass.attachments nested struct with attachment view objects
        (1..N color-attachment-views to render into, a depth-stencil-attachment-view
        to provide the depth-stencil-buffer, and optionally 1..N resolve-attachment-views
        for an MSAA-resolve operation:

            sg_begin_pass(&(sg_pass){
                .action = { ... },
                .attachments = {
                    .colors[0] = color_attachment_view,
                    .resolves[0] = optional_resolve_attachment_view,
                    .depth_stencil = depth_stencil_attachment_view,
                },
            });

        To start a compute-pass, just set the .compute field to true:

            sg_begin_pass(&(sg_pass){ .compute = true });

    --- set the pipeline state for the next draw call with:

            sg_apply_pipeline(sg_pipeline pip)

    --- fill an sg_bindings struct with the resource bindings for the next
        draw- or dispatch-call (0..N vertex buffers, 0 or 1 index buffer, 0..N views,
        0..N samplers), and call

            sg_apply_bindings(const sg_bindings* bindings)

        ...to update the resource bindings. Note that in a compute pass, no vertex-
        or index-buffer bindings can be used, and in render passes, no storage-image bindings
        are allowed. Those restrictions will be checked by the sokol-gfx validation layer.

    --- optionally update shader uniform data with:

            sg_apply_uniforms(int ub_slot, const sg_range* data)

        Read the section 'UNIFORM DATA LAYOUT' to learn about the expected memory layout
        of the uniform data passed into sg_apply_uniforms().

    --- kick off a draw call with:

            sg_draw(int base_element, int num_elements, int num_instances)

        The sg_draw() function unifies all the different ways to render primitives
        in a single call (indexed vs non-indexed rendering, and instanced vs non-instanced
        rendering). In case of indexed rendering, base_element and num_element specify
        indices in the currently bound index buffer. In case of non-indexed rendering
        base_element and num_elements specify vertices in the currently bound
        vertex-buffer(s). To perform instanced rendering, the rendering pipeline
        must be setup for instancing (see sg_pipeline_desc below) and the num_instances
        parameter must be > 1.

        Alternatively, call:

            sg_draw_ex(...)

        to provide a base-vertex and/or base-instance which allows to render
        from different sections of a vertex buffer without rebinding the
        vertex buffer with a different offset. Note that `sg_draw_ex()`
        only has limited portability on OpenGL, check the sg_features struct
        members .draw_base_vertex and .draw_base_instance for runtime support,
        those are generally true on non-GL-backends, and on GL the feature
        flags are set according to the GL version:

            - on GL base_instance != 0 is only supported since GL 4.2
            - on GLES3.x, base_instance != 0 is not supported
            - on GLES3.x, base_vertex is only supported since GLES3.2
              (e.g. not supported on WebGL2)

    --- ...or kick off a dispatch call to invoke a compute shader workload:

            sg_dispatch(int num_groups_x, int num_groups_y, int num_groups_z)

        The dispatch args define the number of 'compute workgroups' processed
        by the currently applied compute shader.

    --- on backends with compute support, indirect-draw or -dispatch is
        supported via

            sg_draw_indirect(sg_buffer buf, int offset)
            sg_dispatch_indirect(sg_buffer buf, int offset)

        For details on indirect-draw/dispatch see the doc section
        'ON INDIRECT DRAW AND DISPATCH'.

    --- finish the current pass with:

            sg_end_pass()

    --- when done with the current frame, call

            sg_commit()

    --- at the end of your program, shutdown sokol_gfx with:

            sg_shutdown()

    --- if you need to destroy resources before sg_shutdown(), call:

            sg_destroy_buffer(sg_buffer buf)
            sg_destroy_image(sg_image img)
            sg_destroy_sampler(sg_sampler smp)
            sg_destroy_shader(sg_shader shd)
            sg_destroy_pipeline(sg_pipeline pip)
            sg_destroy_view(sg_view view)

    --- to set a new viewport rectangle, call:

            sg_apply_viewport(int x, int y, int width, int height, bool origin_top_left)

        ...or if you want to specify the viewport rectangle with float values:

            sg_apply_viewportf(float x, float y, float width, float height, bool origin_top_left)

    --- to set a new scissor rect, call:

            sg_apply_scissor_rect(int x, int y, int width, int height, bool origin_top_left)

        ...or with float values:

            sg_apply_scissor_rectf(float x, float y, float width, float height, bool origin_top_left)

        Both sg_apply_viewport() and sg_apply_scissor_rect() must be called
        inside a rendering pass (e.g. not in a compute pass, or outside a pass)

        Note that sg_begin_pass() will reset both the viewport and scissor
        rectangles to cover the entire framebuffer.

    --- to set dynamic state (stencil-ref or blend-color)

            sg_apply_stencil_ref(uint8_t sref)
            sg_apply_blend_color(sg_color color)

        Those must be called in a render pass and will change the stencil-ref
        or blend-color of the last sg_apply_pipeline(). The next
        sg_apply_pipeline() will then overwrite the dynamic state again.

    --- to populate immutable buffers and images after creation, call:

            sg_write_buffer_unsealed(const sg_write_buffer_desc* desc)
            sg_write_image_unsealed(const sg_write_image_desc* desc)

        These are more flexible alternatives to passing the content in the
        sg_make_buffer or sg_make_image calls. To use these write-unsealed
        calls, create the buffers and images with usage `desc.usage.write_unsealed = true`,
        which creates the resource in 'unsealed resource state'.
        The `sg_write_*_unsealed` functions can only be called on resources
        in unsealed state. After all data has been initialized, call the
        functions `sg_seal_buffer()` or `sg_seal_image()` to transition the
        resource from unsealed into valid state. For more details see the
        doc section `ON POPULATING IMMUTABLE RESOURCES` below.

    --- to write 'transient' data from the CPU side that's 'consumed'
        in the same frame by the GPU side (e.g. the data doesn't need
        to survive into the next frame):

            sg_write_buffer_transient(const sg_write_buffer_desc* desc);
            sg_write_image_transient(const sg_write_image_desc* desc);

        The buffer and image objects which are the destination of
        write-transient calls must have been created with
        `.usage.write_transient = true` and cannot be pass attachments.

        Multiple calls to the write-transient functions are allowed in a frame
        to incrementally populate the resource, but only until the resource is bound
        or used as a copy source.
        After a resource has been used in a frame it cannot be written to until
        the next frame.

        Expect that data written with the write-transient functions will not
        survive into the next frame, e.g. all data written by the CPU is
        expected to be 'consumed' by the GPU in the same frame. Trying to bind a
        write-transient buffer or image that hasn't been written to in the same
        frame is a validation layer error. Calling a write-transient function on
        a resource that isn't used for rendering or compute in the same frame is
        allowed but pointless (because the written data will not persist).

    --- to copy data between resources, call one of the `sg_copy_*` funcs:

            sg_copy_buffer_to_buffer(const sg_copy_buffer_to_buffer_desc* desc);
            sg_copy_buffer_to_image(const sg_copy_buffer_to_image_desc* desc);
            sg_copy_image_to_image(const sg_copy_image_to_image_desc* desc);

        The source resource must have been created with usage .copy_src and
        the destination resource must have been created with usage .copy_dst.

        There are a few backend-specific caveats, for more information see
        the section ON COPYING DATA BETWEEN RESOURCES.

    --- to write CPU-side data persistently into buffer and image resources,
        use a combination of sg_write_buffer_transient() into a 'staging buffer',
        followed by an sg_copy_* call to perform a copy from the staging
        buffer into the destination resource.

        For more information on uploading data persistently into resources see
        the section ON UPLOADING PERSISTENT DATA INTO RESOURCES.

    --- to check at runtime for optional features, limits and pixelformat support,
        call:

            sg_features sg_query_features()
            sg_limits sg_query_limits()
            sg_pixelformat_info sg_query_pixelformat(sg_pixel_format fmt)

    --- if you need to call into the underlying 3D-API directly, you must call:

            sg_reset_state_cache()

        ...before calling sokol_gfx functions again

    --- you can inspect the original sg_desc structure handed to sg_setup()
        by calling sg_query_desc(). This will return an sg_desc struct with
        the default values patched in for any zero-initialized values

    --- you can get a desc struct matching the creation attributes of a
        specific resource object via:

            sg_buffer_desc sg_query_buffer_desc(sg_buffer buf)
            sg_image_desc sg_query_image_desc(sg_image img)
            sg_sampler_desc sg_query_sampler_desc(sg_sampler smp)
            sg_shader_desc sq_query_shader_desc(sg_shader shd)
            sg_pipeline_desc sg_query_pipeline_desc(sg_pipeline pip)
            sg_view_desc sg_query_view_desc(sg_view view)

        ...but NOTE that the returned desc structs may be incomplete, only
        creation attributes that are kept around internally after resource
        creation will be filled in, and in some cases (like shaders) that's
        very little. Any missing attributes will be set to zero. The returned
        desc structs might still be useful as partial blueprint for creating
        similar resources if filled up with the missing attributes.

        Calling the query-desc functions on an invalid resource will return
        completely zeroed structs (it makes sense to check  the resource state
        with sg_query_*_state() first)

    --- you can query the default resource creation parameters through the functions

            sg_buffer_desc sg_query_buffer_defaults(const sg_buffer_desc* desc)
            sg_image_desc sg_query_image_defaults(const sg_image_desc* desc)
            sg_sampler_desc sg_query_sampler_defaults(const sg_sampler_desc* desc)
            sg_shader_desc sg_query_shader_defaults(const sg_shader_desc* desc)
            sg_pipeline_desc sg_query_pipeline_defaults(const sg_pipeline_desc* desc)
            sg_view_desc sg_query_view_defaults(const sg_view_desc* desc)

        These functions take a pointer to a desc structure which may contain
        zero-initialized items for default values. These zero-init values
        will be replaced with their concrete values in the returned desc
        struct.

    --- you can inspect various internal resource runtime values via:

            sg_buffer_info sg_query_buffer_info(sg_buffer buf)
            sg_image_info sg_query_image_info(sg_image img)
            sg_sampler_info sg_query_sampler_info(sg_sampler smp)
            sg_shader_info sg_query_shader_info(sg_shader shd)
            sg_pipeline_info sg_query_pipeline_info(sg_pipeline pip)
            sg_view_info sg_query_view_info(sg_view view)

        ...please note that the returned info-structs are tied quite closely
        to sokol_gfx.h internals, and may change more often than other
        public API functions and structs.

    -- you can query the type/flavour and parent resource of a view:

            sg_view_type sg_query_view_type(sg_view view)
            sg_image sg_query_view_image(sg_view view)
            sg_buffer sg_query_view_buffer(sg_view view)

    --- you can query stats and control stats collection via:

            sg_query_stats()
            sg_enable_stats()
            sg_disable_stats()
            sg_stats_enabled()

    --- you can ask at runtime what backend sokol_gfx.h has been compiled for:

            sg_backend sg_query_backend(void)

    --- you can check if sokol_gfx.h is currently inside a pass, and what
        pass type via:

            sg_pass_state sg_query_pass_state(void)

    --- call the following helper functions to compute the number of
        bytes in a texture row or surface for a specific pixel format.
        These functions might be helpful when preparing image data for consumption
        by sg_make_image() or the sg_write_image_*() functions:

            int sg_query_row_pitch(sg_pixel_format fmt, int width, int row_align_bytes);
            int sg_query_surface_pitch(sg_pixel_format fmt, int width, int height, int row_align_bytes);

        Width and height are generally in number of pixels, but note that 'row' has different meaning
        for uncompressed vs compressed pixel formats: for uncompressed formats, a row is identical
        with a single line of pixels, while in compressed formats, one row is a line of *compression blocks*.

        This is why calling sg_query_surface_pitch() for a compressed pixel format and height
        N, N+1, N+2, ... may return the same result.

        The row_align_bytes parameter is for added flexibility. For tightly packed image
        this should generally be 1, otherwise the row pitch in bytes.

    ON INITIALIZATION:
    ==================
    When calling sg_setup(), a pointer to an sg_desc struct must be provided
    which contains initialization options. These options provide two types
    of information to sokol-gfx:

        (1) upper bounds and limits needed to allocate various internal
            data structures:
                - the max number of resources of each type that can
                  be alive at the same time, this is used for allocating
                  internal pools
                - the max overall size of uniform data that can be
                  updated per frame, including a worst-case alignment
                  per uniform update (this worst-case alignment is 256 bytes)
                - the max size of all transient resource updates
                  (sg_write_buffer/image_transient per frame
                - the max number of compute-dispatch calls in a compute pass
            Not all of those limit values are used by all backends, but it is
            good practice to provide them none-the-less.

        (2) 3D backend "environment information" in a nested sg_environment struct:
            - pointers to backend-specific context- or device-objects (for instance
              the D3D11, WebGPU or Metal device objects)
            - defaults for external swapchain pixel formats and sample counts,
              these will be used as default values in image and pipeline objects,
              and the sg_swapchain struct passed into sg_begin_pass()
            Usually you provide a complete sg_environment struct through
            a helper function, as an example look at the sglue_environment()
            function in the sokol_glue.h header.

    See the documentation block of the sg_desc struct below for more information.


    ON RENDER PASSES
    ================
    Relevant samples:
        - https://floooh.github.io/sokol-html5/offscreen-sapp.html
        - https://floooh.github.io/sokol-html5/offscreen-msaa-sapp.html
        - https://floooh.github.io/sokol-html5/mrt-sapp.html
        - https://floooh.github.io/sokol-html5/mrt-pixelformats-sapp.html

    A render pass groups rendering commands into a set of render target images
    (called 'render pass attachments'). Render target images can be used in subsequent
    passes as textures (it is invalid to use the same image both as render target
    and as texture in the same pass).

    The following sokol-gfx functions must only be called inside a render-pass:

        sg_apply_viewport[f]
        sg_apply_scissor_rect[f]
        sg_apply_stencil_ref
        sg_apply_blend_color
        sg_draw
        sg_draw_ex
        sg_draw_indirect

    The following function may be called inside a render- or compute-pass, but
    not outside a pass:

        sg_apply_pipeline
        sg_apply_bindings
        sg_apply_uniforms

    A frame must have at least one 'swapchain render pass' which renders into an
    externally provided swapchain provided as an sg_swapchain struct to the
    sg_begin_pass() function. If you use sokol_gfx.h together with sokol_app.h,
    just call the sglue_swapchain() helper function in sokol_glue.h to
    provide the swapchain information. Otherwise the following information
    must be provided:

        - the color pixel-format of the swapchain's render surface
        - an optional depth/stencil pixel format if the swapchain
          has a depth/stencil buffer
        - an optional sample-count for MSAA rendering
        - NOTE: the above three values can be zero-initialized, in that
          case the defaults from the sg_environment struct will be used that
          had been passed to the sg_setup() function.
        - a number of backend specific objects:
            - GL/GLES3: just a GL framebuffer handle
            - D3D11:
                - an ID3D11RenderTargetView for the rendering surface
                - if MSAA is used, an ID3D11RenderTargetView as
                  MSAA resolve-target
                - an optional ID3D11DepthStencilView for the
                  depth/stencil buffer
            - WebGPU
                - a WGPUTextureView object for the rendering surface
                - if MSAA is used, a WGPUTextureView object as MSAA resolve target
                - an optional WGPUTextureView for the
            - Metal (NOTE that the roles of provided surfaces is slightly
              different in Metal than in D3D11 or WebGPU, notably, the
              CAMetalDrawable is either rendered to directly, or serves
              as MSAA resolve target):
                - a CAMetalDrawable object which is either rendered
                  into directly, or in case of MSAA rendering, serves
                  as MSAA-resolve-target
                - if MSAA is used, an multisampled MTLTexture where
                  rendering goes into
                - an optional MTLTexture for the depth/stencil buffer

    A sg_swapchain struct provided to sg_begin_pass() can indicate that the
    swapchain is in an 'invalid state' via the boolean `sg_swapchain.invalid`.
    When this flag is set, all other sg_swapchain members must be zeroed.
    An invalid swapchain will cause all rendering operations in that pass
    to be silently skipped.

    It's recommended that you create a helper function which returns an
    initialized sg_swapchain struct by value. This can then be directly plugged
    into the sg_begin_pass function like this:

        sg_begin_pass(&(sg_pass){ .swapchain = sglue_swapchain() });

    As an example for such a helper function check out the function sglue_swapchain()
    in the sokol_glue.h header.

    For offscreen render passes, the render target images used in a render pass
    must be provided as sg_view objects specialized for the specific pass-attachment
    types:

        - color-attachment-views for color-rendering
        - depth-stencil-attachment-views for the depth-stencil-buffer surface
        - resolve-attachment-views for MSAA-resolve operations

    For a simple offscreen scenario with one color-, one depth-stencil-render
    target and without multisampling, setting up the required image-
    and view-objects looks like this:

    First create two render target images, one with a color pixel format,
    and one with the depth- or depth-stencil pixel format. Both images
    must have the same dimensions. Also not the usage flags:

        const sg_image color_img = sg_make_image(&(sg_image_desc){
            .usage.color_attachment = true,
            .width = 256,
            .height = 256,
            .pixel_format = SG_PIXELFORMAT_RGBA8,
            .sample_count = 1,
        });
        const sg_image depth_img = sg_make_image(&(sg_image_desc){
            .usage.depth_stencil_attachment = true,
            .width = 256,
            .height = 256,
            .pixel_format = SG_PIXELFORMAT_DEPTH,
            .sample_count = 1,
        });

    NOTE: when creating render target images, have in mind that some default values
    are aligned with the default environment attributes in the sg_environment struct
    that was passed into the sg_setup() call:

        - the default value for sg_image_desc.pixel_format is taken from
          sg_environment.defaults.color_format
        - the default value for sg_image_desc.sample_count is taken from
          sg_environment.defaults.sample_count
        - the default value for sg_image_desc.num_mipmaps is always 1

    Next, create two view objects, one color-attachment-view and one
    depth-stencil-attachment view:

        const sg_view color_att_view = sg_make_view(&(sg_view_desc){
            .color_attachment.image = color_img,
        });
        const sg_view depth_att_view = sg_make_view(&(sg_view_desc){
            .depth_stencil_attachment.image = depth_img,
        });

    You'll typically also want to create a texture-view on the color image
    to sample the color attachment image as texture in a later pass:

        const sg_view tex_view = sg_make_view(&(sg_view_desc){
            .texture.image = color_img,
        });

    The attachment-view objects are then passed into the sg_begin_pass function in
    place of the nested swapchain struct:

        sg_begin_pass(&(sg_pass){
            .attachments = {
                .colors[0] = color_att_view,
                .depth_stencil = depth_att_view,
            },
        });

    ...in a later pass when you want to sample the color attachment image as
    texture, use the texture view in the sg_apply_bindings() call:

        sg_apply_bindings(&(sg_bindings){
            .vertex_buffers[0] = ...,
            .index_buffer = ...,
            .views[VIEW_tex] = tex_view,
            .samplers[SMP_smp] = smp,
        });

    Swapchain and offscreen passes form dependency trees with a swapchain
    pass at the root, offscreen passes as nodes, and attachment images as
    dependencies between passes.

    sg_pass_action structs are used to define actions that should happen at the
    start and end of render passes (such as clearing pass attachments to a
    specific color or depth-value, or performing an MSAA resolve operation at
    the end of a pass).

    A typical sg_pass_action object which clears the color attachment to black
    might look like this:

        const sg_pass_action pass_action = {
            .colors[0] = {
                .load_action = SG_LOADACTION_CLEAR,
                .clear_value = { 0.0f, 0.0f, 0.0f, 1.0f }
            }
        };

    This omits the defaults for the color attachment store action, and
    the depth-stencil-attachments actions. The same pass action with the
    defaults explicitly filled in would look like this:

        const sg_pass_action pass_action = {
            .colors[0] = {
                .load_action = SG_LOADACTION_CLEAR,
                .store_action = SG_STOREACTION_STORE,
                .clear_value = { 0.0f, 0.0f, 0.0f, 1.0f }
            },
            .depth = {
                .load_action = SG_LOADACTION_CLEAR,
                .store_action = SG_STOREACTION_DONTCARE,
                .clear_value = 1.0f,
            },
            .stencil = {
                .load_action = SG_LOADACTION_CLEAR,
                .store_action = SG_STOREACTION_DONTCARE,
                .clear_value = 0
            }
        };

    With the sg_pass object and sg_pass_action struct in place everything
    is ready now for the actual render pass:

        sg_begin_pass(&(sg_pass){
            .action = pass_action,
            .swapchain = sglue_swapchain()
        });
        ...
        sg_end_pass();

    ...of alternatively in one offscreen pass:

        sg_begin_pass(&(sg_pass){
            .action = pass_action,
            .attachments = {
                .colors[0] = color_att_view,
                .depth_stencil = ds_att_view,
            },
        });
        ...
        sg_end_pass();

    Offscreen rendering can also go into a mipmap, or a slice/face of
    a cube-, array- or 3d-image (which some restrictions, for instance
    it's not possible to create a 3D image with a depth/stencil pixel format,
    these exceptions are generally caught by the sokol-gfx validation layer).

    The mipmap/slice selection is baked into the attachment-view objects, for
    instance to create a color-attachment-view for rendering into mip-level
    2 and slice 3 of an array texture:

        const sg_view color_att_view = sg_make_view(&(sg_view_desc){
            .color_attachment = {
                .image = color_img,
                .mip_level = 2,
                .slice = 3,
            },
        });

    If MSAA offscreen rendering is desired, the multi-sample rendering result
    must be 'resolved' into a separate 'resolve image', before that image can
    be used as texture.

    Setting up MSAA offscreen 3D rendering requires three image objects
    (one color-attachment image with a sample count > 1), a resolve-attachment
    image with a sample count of 1, and a depth-stencil-attachment image
    with the same sample count as the color-attachment image:

        const sg_image color_img = sg_make_image(&(sg_image_desc){
            .usage.color_attachment = true,
            .width = 256,
            .height = 256,
            .pixel_format = SG_PIXELFORMAT_RGBA8,
            .sample_count = 4,
        });
        const sg_image resolve_img = sg_make_image(&(sg_image_desc){
            .usage.resolve_attachment = true,
            .width = 256,
            .height = 256,
            .pixel_format = SG_PIXELFORMAT_RGBA8,
            .sample_count = 1,
        });
        const sg_image depth_img = sg_make_image(&(sg_image_desc){
            .usage.depth_stencil_attachment = true,
            .width = 256,
            .height = 256,
            .pixel_format = SG_PIXELFORMAT_DEPTH,
            .sample_count = 4,
        });

    Next you'll need the corresponding attachment-view objects:

        const sg_view color_att_view = sg_make_view(&(sg_view_desc){
            .color_attachment.image = color_img,
        });
        const sg_view resolve_att_view = sg_make_view(&(sg_view_desc){
            .resolve_attachment.image = resolve_img,
        });
        const sg_view depth_att_view = sg_make_view(&(sg_view_desc){
            .depth_stencil_attachment.image = depth_img,
        });

    To sample the rendered image as a texture in a later pass you'll also
    need a texture-view on the resolve-attachment-image (not the color-attachment-image!):

        const sg_view tex_view = sg_make_view(&(sg_view_desc){
            .texture.image = resolve_img,
        });

    Next start the render pass with all attachment-views, as soon as a
    resolve-attachment-view is provided, an MSAA resolve operation will happen
    at the end of the pass. Also note that the content of the MSAA color-attachment-image
    doesn't need to be preserved, since it's only needed until the MSAA-resolve
    at the end of the pass, so the .store_action should be set to "don't care":

        sg_begin_pass(&(sg_pass){
            .attachments = {
                .colors[0] = color_att_view,
                .resolves[0] = resolve_att_view,
                .depth_stencil = depth_att_view,
            },
            .action = {
                .colors[0] = {
                    .load_action = SG_LOADACTION_CLEAR,
                    .store_action = SG_STOREACTION_DONTCARE,
                    .clear_value = { 0.0f, 0.0f, 0.0f, 1.0f },
                }
            },
        });

    ...in a later pass, use the texture-view that had been created on the
    resolve-image to use the rendering result as texture:

        sg_apply_bindings(&(sg_bindings){
            .vertex_buffers[0] = ...,
            .index_buffer = ...,
            .views[VIEW_tex] = tex_view,
            .samplers[SMP_smp] = smp,
        });

    ON COMPUTE PASSES
    =================
    Compute passes are used to update the content of storage buffers and
    storage images by running compute shader code on
    the GPU. Updating storage resources with a compute shader will almost always
    be more efficient than computing the same data on the CPU and then uploading
    it via `sg_write_buffer/image_transient()`.

    NOTE: compute passes are only supported on the following platforms and
    backends:

        - macOS and iOS with Metal
        - Windows with D3D11 and OpenGL
        - Linux with OpenGL or GLES3.1+
        - Web with WebGPU
        - Android with GLES3.1+

    ...this means compute shaders can't be used on the following platform/backend
    combos (the same restrictions apply to using storage buffers without compute
    shaders):

        - macOS with GL
        - iOS with GLES3
        - Web with WebGL2

    A compute pass is started with:

        sg_begin_pass(&(sg_pass){ .compute = true });

    ...and finished with a regular:

        sg_end_pass();

    Typically the following functions will be called inside a compute pass:

        sg_apply_pipeline()
        sg_apply_bindings()
        sg_apply_uniforms()
        sg_dispatch()
        sg_dispatch_indirect()

    The following functions are disallowed inside a compute pass
    and will cause validation layer errors:

        sg_apply_viewport[f]()
        sg_apply_scissor_rect[f]()
        sg_apply_stencil_ref()
        sg_apply_blend_color()
        sg_draw()
        sg_draw_ex()
        sg_draw_indirect()

    Only special 'compute shaders' and 'compute pipelines' can be used in
    compute passes. A compute shader only has a compute-function instead
    of a vertex- and fragment-function pair, and it doesn't accept vertex-
    and index-buffers as bindings, only storage-buffer-views (readable
    and writable), storage-image-views (read/write or writeonly) and
    texture-views (read-only).

    A compute pipeline is created by providing a compute shader object,
    setting the .compute creation parameter to true and not defining any
    'render state':

        sg_pipeline pip = sg_make_pipeline(&(sg_pipeline_desc){
            .compute = true,
            .shader = compute_shader,
        });

    The sg_apply_bindings and sg_apply_uniforms calls are the same as in
    render passes, with the exception that no vertex- and index-buffers
    can be bound in the sg_apply_bindings call.

    Finally to kick off a compute workload, call sg_dispatch with the
    number of workgroups in the x, y and z-dimension:

        sg_dispatch(int num_groups_x, int num_groups_y, int num_groups_z)

    Also see the following compute-shader samples:

        - https://floooh.github.io/sokol-webgpu/instancing-compute-sapp.html
        - https://floooh.github.io/sokol-webgpu/computeboids-sapp.html
        - https://floooh.github.io/sokol-webgpu/imageblur-sapp.html


    ON SHADER CREATION
    ==================
    sokol-gfx doesn't come with an integrated shader cross-compiler, instead
    backend-specific shader sources or binary blobs need to be provided when
    creating a shader object, along with reflection information about the
    shader resource binding interface needed to bind sokol-gfx resources to the
    proper shader inputs.

    The easiest way to provide all this shader creation data is to use the
    sokol-shdc shader compiler tool to compile shaders from a common
    GLSL syntax into backend-specific sources or binary blobs, along with
    shader interface information and uniform blocks and storage buffer array items
    mapped to C structs.

    To create a shader using a C header which has been code-generated by sokol-shdc:

        // include the C header code-generated by sokol-shdc:
        #include "myshader.glsl.h"
        ...

        // create shader using a code-generated helper function from the C header:
        sg_shader shd = sg_make_shader(myshader_shader_desc(sg_query_backend()));

    The samples in the 'sapp' subdirectory of the sokol-samples project
    also use the sokol-shdc approach:

        https://github.com/floooh/sokol-samples/tree/master/sapp

    If you're planning to use sokol-shdc, you can stop reading here, instead
    continue with the sokol-shdc documentation:

        https://github.com/floooh/sokol-tools/blob/master/docs/sokol-shdc.md

    To create shaders with backend-specific shader code or binary blobs,
    the sg_make_shader() function requires the following information:

    - Shader code or shader binary blobs for the vertex- and fragment-, or the
      compute-shader-stage:
        - for the desktop GL backend, source code can be provided in '#version 410' or
          '#version 430', version 430 is required when using storage buffers and
          compute shaders, but note that this is not available on macOS
        - for the GLES3 backend, source code must be provided in '#version 300 es' or
          '#version 310 es' syntax (version 310 is required for storage buffer and
          compute shader support, but note that this is not supported on WebGL2)
        - for the D3D11 backend, shaders can be provided as source or binary
          blobs, the source code can be in HLSL4.0 (for compatibility with old
          low-end GPUs) or preferably in HLSL5.0 syntax, note that when
          shader source code is provided for the D3D11 backend, sokol-gfx will
          dynamically load 'd3dcompiler_47.dll'
        - for the Metal backends, shaders can be provided as source or binary blobs, the
          MSL version should be in 'metal-1.1' (other versions may work but are not tested)
        - for the WebGPU backend, shaders must be provided as WGSL source code
        - optionally the following shader-code related attributes can be provided:
            - an entry function name (only on D3D11 or Metal, but not OpenGL)
            - on D3D11 only, a compilation target (default is "vs_4_0" and "ps_4_0")

    - Information about the input vertex attributes used by the vertex shader,
      most of that backend-specific:
        - An optional 'base type' (float, signed-/unsigned-int) for each vertex
          attribute. When provided, this is used by the validation layer to check
          that the CPU-side input vertex format is compatible with the input
          vertex declaration of the vertex shader.
        - Metal: no location information needed since vertex attributes are always bound
          by their attribute location defined in the shader via '[[attribute(N)]]'
        - WebGPU: no location information needed since vertex attributes are always
          bound by their attribute location defined in the shader via `@location(N)`
        - GLSL: vertex attribute names can be optionally provided, in that case their
          location will be looked up by name, otherwise, the vertex attribute location
          can be defined with 'layout(location = N)'
        - D3D11: a 'semantic name' and 'semantic index' must be provided for each vertex
          attribute, e.g. if the vertex attribute is defined as 'TEXCOORD1' in the shader,
          the semantic name would be 'TEXCOORD', and the semantic index would be '1'

      NOTE that vertex attributes currently must not have gaps. This requirement
      may be relaxed in the future.

    - Specifically for Metal compute shaders, the 'number of threads per threadgroup'
      must be provided. Normally this is extracted by sokol-shdc from the GLSL
      shader source code. For instance the following statement in the input
      GLSL:

        layout(local_size_x=64, local_size_y=1, local_size_z=1) in;

      ...will be communicated to the sokol-gfx Metal backend in the
      code-generated sg_shader_desc struct:

        (sg_shader_desc){
            .mtl_threads_per_threadgroup = { .x = 64, .y = 1, .z = 1 },
        }

    - Information about each uniform block binding used in the shader:
        - the shader stage of the uniform block (vertex, fragment or compute)
        - the size of the uniform block in number of bytes
        - a memory layout hint (currently 'native' or 'std140') where 'native' defines a
          backend-specific memory layout which shouldn't be used for cross-platform code.
          Only std140 guarantees a backend-agnostic memory layout.
        - a backend-specific bind slot:
            - D3D11/HLSL: the buffer register N (`register(bN)`) where N is 0..7
            - Metal/MSL: the buffer bind slot N (`[[buffer(N)]]`) where N is 0..7
            - WebGPU: the binding N in `@group(0) @binding(N)` where N is 0..15
        - For GLSL only: a description of the internal uniform block layout, which maps
          member types and their offsets on the CPU side to uniform variable names
          in the GLSL shader
        - please also NOTE the documentation sections about UNIFORM DATA LAYOUT
          and CROSS-BACKEND COMMON UNIFORM DATA LAYOUT below!

    - A description of each resource binding (texture-, storage-buffer-
      and storage-image-bindings) which directly map to the sg_bindings.view[]
      array slots.

      Each resource binding slot comes in three flavours:

        1. Texture bindings with the following properties:
            - the shader stage of the texture (vertex, fragment or compute)
            - the expected image type:
                - SG_IMAGETYPE_2D
                - SG_IMAGETYPE_CUBE
                - SG_IMAGETYPE_3D
                - SG_IMAGETYPE_ARRAY
            - the expected 'image sample type':
                - SG_IMAGESAMPLETYPE_FLOAT
                - SG_IMAGESAMPLETYPE_DEPTH
                - SG_IMAGESAMPLETYPE_SINT
                - SG_IMAGESAMPLETYPE_UINT
                - SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT
            - a flag whether the texture is expected to be multisampled
            - a backend-specific bind slot:
                - D3D11/HLSL: the texture register N (`register(tN)`) where N is 0..31
                (in HLSL, readonly storage buffers and texture share the same bind space)
                - Metal/MSL: the texture bind slot N (`[[texture(N)]]`) where N is 0..31
                (the bind slot must not collide with storage image bindings on the same stage)
                - WebGPU/WGSL: the binding N in `@group(1) @binding(N)` where N is 0..127

        2. Storage buffer bindings with the following properties:
            - the shader stage of the storage buffer
            - a boolean 'readonly' flag, this is used for validation and hazard
            tracking in some 3D backends. Note that in render passes, read/write
            storage buffer bindings are only allowed in fragment shaders. Only
            use read/write storage buffer bindings when actually writing to the
            storage buffer in shaders, otherwise use readonly bindings.
            - a backend-specific bind slot:
                - D3D11/HLSL:
                    - for readonly storage buffer bindings: the texture register N
                    (`register(tN)`) where N is 0..31 (in HLSL, readonly storage
                    buffers and textures share the same bind space for
                    'shader resource views')
                    - for read/write storage buffer bindings in compute shaders:
                    the UAV register N (`register(uN)`) where N is 0..31
                    - for read/write storage buffer bindings in fragment shaders:
                    the UAV register N (`register(uN)`) where N must be offset
                    by the number of color attachments (e.g. for the normal
                    case of 1 color attachment, N must be 1..31)
                - Metal/MSL: the buffer bind slot N (`[[buffer(N)]]`) where N is 8..23
                - WebGPU/WGSL: the binding N in `@group(1) @binding(N)` where N is 0..127
                - GL/GLSL: the buffer binding N in `layout(binding=N)`
                  where N is 0..sg_limits.max_storage_buffer_bindings_per_stage
            - note that storage buffer bindings are not supported on all backends
            and platforms

        3. Storage image bindings with the following properties:
            - the shader stage (*must* be compute)
            - the expected image type:
                - SG_IMAGETYPE_2D
                - SG_IMAGETYPE_CUBE
                - SG_IMAGETYPE_3D
                - SG_IMAGETYPE_ARRAY
            - the 'access pixel format', this is currently limited to:
                - SG_PIXELFORMAT_RGBA8
                - SG_PIXELFORMAT_RGBA8SN/UI/SI
                - SG_PIXELFORMAT_RGBA16UI/SI/F
                - SG_PIXELFORMAT_R32UIUI/SI/F
                - SG_PIXELFORMAT_RG32UI/SI/F
                - SG_PIXELFORMAT_RGBA32UI/SI/F
            - the access type (readwrite or writeonly)
            - a backend-specific bind slot:
                - D3D11/HLSL: the UAV register N (`register(uN)` where N is 0..31, the
                bind slot must not collide with UAV storage buffer bindings
                - Metal/MSL: the texture bind slot N (`[[texture(N)]])` where N is 0..31,
                the bind slot must not collide with other texture bindings on the same
                stage
                - WebGPU/WGSL: the binding N in `@group(1) @binding(N)` where N is 0..127
                - GL/GLSL: the buffer binding N in `layout(binding=N)`
                  where N is 0.._sg.max_storage_image_bindings_per_stage
            - note that storage image bindings are not supported on all backends and platforms

    - A description of each sampler used in the shader:
        - the shader stage of the sampler (vertex, fragment or compute)
        - the expected sampler type:
            - SG_SAMPLERTYPE_FILTERING,
            - SG_SAMPLERTYPE_NONFILTERING,
            - SG_SAMPLERTYPE_COMPARISON,
        - a backend-specific bind slot:
            - D3D11/HLSL: the sampler register N (`register(sN)`) where N is 0..(SG_MAX_SAMPLER_BINDSLOTS-1)
            - Metal/MSL: the sampler bind slot N (`[[sampler(N)]]`) where N is 0..(SG_MAX_SAMPLER_BINDSLOTS-1)
            - WebGPU/WGSL: the binding N in `@group(1) @binding(N)` where N is 0..127

    - An array of 'texture-sampler-pairs' used by the shader to sample textures,
      for D3D11, Metal and WebGPU this is used for validation purposes to check
      whether the texture and sampler are compatible with each other (especially
      WebGPU is very picky about combining the correct
      texture-sample-type with the correct sampler-type). For GLSL an
      additional 'combined-image-sampler name' must be provided because 'OpenGL
      style GLSL' cannot handle separate texture and sampler objects, but still
      groups them into a traditional GLSL 'sampler object'.

    Compatibility rules for image-sample-type vs sampler-type are as follows:

        - SG_IMAGESAMPLETYPE_FLOAT => (SG_SAMPLERTYPE_FILTERING or SG_SAMPLERTYPE_NONFILTERING)
        - SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT => SG_SAMPLERTYPE_NONFILTERING
        - SG_IMAGESAMPLETYPE_SINT => SG_SAMPLERTYPE_NONFILTERING
        - SG_IMAGESAMPLETYPE_UINT => SG_SAMPLERTYPE_NONFILTERING
        - SG_IMAGESAMPLETYPE_DEPTH => SG_SAMPLERTYPE_COMPARISON

    Backend-specific bindslot ranges (not relevant when using sokol-shdc):

        - D3D11/HLSL:
            - separate bindslot space per shader stage
            - uniform block bindings (as cbuffer): `register(b0..b7)`
            - texture- and readonly storage-buffer-bindings: `register(t0..t31)`
            - read/write storage-buffer- and storage-image-bindings in
              compute shaders: `register(u0..u31)`
            - read/write storage-buffer-bindings in fragment shaders: `register(uN..u31)`
              where N is >= the number of color attachments
            - samplers: `register(s0..s13)`
        - Metal/MSL:
            - separate bindslot space per shader stage
            - uniform blocks: `[[buffer(0..7)]]`
            - storage buffers: `[[buffer(8..23)]]`
            - textures and storage image bindings: `[[texture(0..31)]]`
            - samplers: `[[sampler(0..13)]]`
        - WebGPU/WGSL:
            - common bindslot space across shader stages
            - uniform blocks: `@group(0) @binding(0..15)`
            - textures, storage-images, storage-buffers and sampler: `@group(1) @binding(0..127)`
        - GL/GLSL:
            - uniforms and image-samplers are bound by name
            - storage buffer bindings: `layout(std430, binding=0..sg_limits.max_storage_buffer_bindings_per_stage` (common
              bindslot space across shader stages)
            - storage image bindings: `layout(binding=0..sg_limits.max_storage_image_bindings_per_stage, [access_format])`

    For example code of how to create backend-specific shader objects,
    please refer to the following samples:

        - for D3D11:    https://github.com/floooh/sokol-samples/tree/master/d3d11
        - for Metal:    https://github.com/floooh/sokol-samples/tree/master/metal
        - for OpenGL:   https://github.com/floooh/sokol-samples/tree/master/glfw
        - for GLES3:    https://github.com/floooh/sokol-samples/tree/master/html5
        - for WebGPU:   https://github.com/floooh/sokol-samples/tree/master/wgpu


    ON SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT AND SG_SAMPLERTYPE_NONFILTERING
    ========================================================================
    The WebGPU backend introduces the concept of 'unfilterable-float' textures,
    which can only be combined with 'nonfiltering' samplers (this is a restriction
    specific to WebGPU, but since the same sokol-gfx code should work across
    all backend, the sokol-gfx validation layer also enforces this restriction
    - the alternative would be undefined behaviour in some backend APIs on
    some devices).

    The background is that some mobile devices (most notably iOS devices) can
    not perform linear filtering when sampling textures with certain pixel
    formats, most notable the 32F formats:

        - SG_PIXELFORMAT_R32F
        - SG_PIXELFORMAT_RG32F
        - SG_PIXELFORMAT_RGBA32F

    The information of whether a shader is going to be used with such an
    unfilterable-float texture must already be provided in the sg_shader_desc
    struct when creating the shader (see the above section "ON SHADER CREATION").

    If you are using the sokol-shdc shader compiler, the information whether a
    texture/sampler binding expects an 'unfilterable-float/nonfiltering'
    texture/sampler combination cannot be inferred from the shader source
    alone, you'll need to provide this hint via annotation-tags. For instance
    here is an example from the ozz-skin-sapp.c sample shader which samples an
    RGBA32F texture with skinning matrices in the vertex shader:

    ```glsl
    @image_sample_type joint_tex unfilterable_float
    uniform texture2D joint_tex;
    @sampler_type smp nonfiltering
    uniform sampler smp;
    ```

    This will result in SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT and
    SG_SAMPLERTYPE_NONFILTERING being written to the code-generated
    sg_shader_desc struct.


    ON VERTEX FORMATS
    =================
    Sokol-gfx implements the same strict mapping rules from CPU-side
    vertex component formats to GPU-side vertex input data types:

    - float and packed normalized CPU-side formats must be used as
      floating point base type in the vertex shader
    - packed signed-integer CPU-side formats must be used as signed
      integer base type in the vertex shader
    - packed unsigned-integer CPU-side formats must be used as unsigned
      integer base type in the vertex shader

    These mapping rules are enforced by the sokol-gfx validation layer,
    but only when sufficient reflection information is provided in
    `sg_shader_desc.attrs[].base_type`. This is the case when sokol-shdc
    is used, otherwise the default base_type will be SG_SHADERATTRBASETYPE_UNDEFINED
    which causes the sokol-gfx validation check to be skipped (of course you
    can also provide the per-attribute base type information manually when
    not using sokol-shdc).

    The detailed mapping rules from SG_VERTEXFORMAT_* to GLSL data types
    are as follows:

    - FLOAT[*] => float, vec*
    - BYTE4N => vec* (scaled to -1.0 .. +1.0)
    - UBYTE4N => vec* (scaled to 0.0 .. +1.0)
    - SHORT[*]N => vec* (scaled to -1.0 .. +1.0)
    - USHORT[*]N => vec* (scaled to 0.0 .. +1.0)
    - INT[*] => int, ivec*
    - UINT[*] => uint, uvec*
    - BYTE4 => int*
    - UBYTE4 => uint*
    - SHORT[*] => int*
    - USHORT[*] => uint*

    NOTE that sokol-gfx only provides vertex formats with sizes of a multiple
    of 4 (e.g. BYTE4N but not BYTE2N). This is because vertex components must
    be 4-byte aligned anyway.


    UNIFORM DATA LAYOUT:
    ====================
    NOTE: if you use the sokol-shdc shader compiler tool, you don't need to worry
    about the following details.

    The data that's passed into the sg_apply_uniforms() function must adhere to
    specific layout rules so that the GPU shader finds the uniform block
    items at the right offset.

    For the D3D11 and Metal backends, sokol-gfx only cares about the size of uniform
    blocks, but not about the internal layout. The data will just be copied into
    a uniform/constant buffer in a single operation and it's up you to arrange the
    CPU-side layout so that it matches the GPU side layout. This also means that with
    the D3D11 and Metal backends you are not limited to a 'cross-platform' subset
    of uniform variable types.

    If you ever only use one of the D3D11, Metal *or* WebGPU backend, you can stop reading here.

    For the GL backends, the internal layout of uniform blocks matters though,
    and you are limited to a small number of uniform variable types. This is
    because sokol-gfx must be able to locate the uniform block members in order
    to upload them to the GPU with glUniformXXX() calls.

    To describe the uniform block layout to sokol-gfx, the following information
    must be passed to the sg_make_shader() call in the sg_shader_desc struct:

        - a hint about the used packing rule (either SG_UNIFORMLAYOUT_NATIVE or
          SG_UNIFORMLAYOUT_STD140)
        - a list of the uniform block members types in the correct order they
          appear on the CPU side

    For example if the GLSL shader has the following uniform declarations:

        uniform mat4 mvp;
        uniform vec2 offset0;
        uniform vec2 offset1;
        uniform vec2 offset2;

    ...and on the CPU side, there's a similar C struct:

        typedef struct {
            float mvp[16];
            float offset0[2];
            float offset1[2];
            float offset2[2];
        } params_t;

    ...the uniform block description in the sg_shader_desc must look like this:

        sg_shader_desc desc = {
            .vs.uniform_blocks[0] = {
                .size = sizeof(params_t),
                .layout = SG_UNIFORMLAYOUT_NATIVE,  // this is the default and can be omitted
                .uniforms = {
                    // order must be the same as in 'params_t':
                    [0] = { .name = "mvp", .type = SG_UNIFORMTYPE_MAT4 },
                    [1] = { .name = "offset0", .type = SG_UNIFORMTYPE_VEC2 },
                    [2] = { .name = "offset1", .type = SG_UNIFORMTYPE_VEC2 },
                    [3] = { .name = "offset2", .type = SG_UNIFORMTYPE_VEC2 },
                }
            }
        };

    With this information sokol-gfx can now compute the correct offsets of the data items
    within the uniform block struct.

    The SG_UNIFORMLAYOUT_NATIVE packing rule works fine if only the GL backends are used,
    but for proper D3D11/Metal/GL a subset of the std140 layout must be used which is
    described in the next section:


    CROSS-BACKEND COMMON UNIFORM DATA LAYOUT
    ========================================
    For cross-platform / cross-3D-backend code it is important that the same uniform block
    layout on the CPU side can be used for all sokol-gfx backends. To achieve this,
    a common subset of the std140 layout must be used:

    - The uniform block layout hint in sg_shader_desc must be explicitly set to
      SG_UNIFORMLAYOUT_STD140.
    - Only the following GLSL uniform types can be used (with their associated sokol-gfx enums):
        - float => SG_UNIFORMTYPE_FLOAT
        - vec2  => SG_UNIFORMTYPE_FLOAT2
        - vec3  => SG_UNIFORMTYPE_FLOAT3
        - vec4  => SG_UNIFORMTYPE_FLOAT4
        - int   => SG_UNIFORMTYPE_INT
        - ivec2 => SG_UNIFORMTYPE_INT2
        - ivec3 => SG_UNIFORMTYPE_INT3
        - ivec4 => SG_UNIFORMTYPE_INT4
        - mat4  => SG_UNIFORMTYPE_MAT4
    - Alignment for those types must be as follows (in bytes):
        - float => 4
        - vec2  => 8
        - vec3  => 16
        - vec4  => 16
        - int   => 4
        - ivec2 => 8
        - ivec3 => 16
        - ivec4 => 16
        - mat4  => 16
    - Arrays are only allowed for the following types: vec4, int4, mat4.

    Note that the HLSL cbuffer layout rules are slightly different from the
    std140 layout rules, this means that the cbuffer declarations in HLSL code
    must be tweaked so that the layout is compatible with std140.

    The by far easiest way to tackle the common uniform block layout problem is
    to use the sokol-shdc shader cross-compiler tool!


    ON POPULATING IMMUTABLE RESOURCES
    =================================
    There's two ways to initialize immutable resources (buffers and images)
    with data:

    1. directly in the sg_make_buffer and sg_make_image calls via the nested
       structs sg_buffer_desc.data and sg_image_desc.data
    2. after creation via the sg_write_buffer_unsealed and sg_write_image_unsealed
       calls

    Passing the initial data (i.e. point (1)) right into the sg_make_buffer and
    sg_make_image functions is preferred when that data already exists as a data
    blob with the right data layout in memory, e.g.:

    ```c
    uint8_t vertex_data[] = { ... };
    const sg_buffer buf = sg_make_buffer(&(sg_buffer_desc){
        .data = SG_RANGE(vertex_data),
    });
    ```

    ```c
    uint8_t image_data[] = { ... };
    const sg_image img = sg_make_image(&(sg_image_desc){
        .data = SG_RANGE(image_data),
        // ... more create options
    });
    ```

    Using the 'write-unsealed' functions is a bit more effort but
    much more flexible (especially for initializing image data).

    The general procedure for initializing immutable resources after creation
    is:

    1. Create the resource in resource state 'unsealed' via the write_unsealed
       usage flag:

        For buffers:
        ```c
        const sg_buffer buf = sg_make_buffer(&(sg_buffer_desc){
            .usage.write_unsealed = true,
            .size = buffer_size,
        });

        For images:
        ```c
        const sg_image img = sg_make_image(&(sg_image_desc){
            .usage.write_unsealed = true,
            // ...further image creation options
        });
        ```

    2. Populate the unsealed resources with one or multiple write-unsealed
       calls.

        For buffers:
        ```c
        sg_write_buffer_unsealed(&(sg_write_buffer_desc){
            .src = {
                .data = {
                    .ptr = src_data_ptr,
                    .size = src_data_size,
                },
                .offset = ...,  // optional offset into src.data
            },
            .dst = {
                .buffer = buf,
                .offset = ...,  // optional offset into buffer
            },
            .size = ...,  // optional number of bytes to write
        });
        ```

        You can usually omit `.src.offset`, `.dst.offset` and `.size`. In
        that case all data pointed to by `.src.data` will be copied to the
        start of the buffer, e.g. the simplest possible `sg_write_buffer_unsealed`
        call looks like this:
        ```c
        uint8_t vertex_data[] = { ... };
        sg_write_buffer_unsealed(&(sg_write_buffer_desc){
            .src.data = SG_RANGE(vertex_data),
            .dst.buffer = buf,
        });
        ```

        For images the write-unsealed call works per mip-level:
        ```c
        sg_write_image_unsealed(&(sg_write_image_desc){
            .src = {
                .data = {
                    .ptr = src_data_ptr,
                    .size = src_data_size,
                },
                .offset = ...,          // optional offset into source data
                .bytes_per_row = ...,   // optional bytes per row of source data
                .bytes_per_slice = ..., // optional bytes per slice of source data
            },
            .dst = {
                .image = img,
                .mip_level = ...,       // the miplevel to write into
                .x = ...,               // x position of region to write in pixels
                .y = ...,               // y position of region to write in pixels
                .slice = ...,           // array/cubemap/3d slice index to write to
            },
            .size = {
                .width = ...,           // width in pixels of region to write in pixels
                .height = ...,          // height in pixels of region to write in pixels
                .num_slices = ...,      // number of array/cubemap/3d slices to write
            },
        });
        ```

        Most of the sg_write_image_unsealed options have useful defaults,
        for instance to initialize the entire first mip level with data that's
        tightly packed in memory the call looks much simpler:
        ```c
        uint8_t mip_data = { ... };
        sg_write_image_unsealed(&(sg_write_image_desc){
            .src.data = SG_RANGE(mip_data),
            .dst.image = img,
        });
        ```

    3. After all data has been written to the unsealed resources, 'seal'
       the resource by calling:
        ```c
        sg_seal_buffer(buf);
        sg_seal_image(img);
        ```

        This transitions the resource state from 'unsealed' to 'valid' and allows
        the resource to be bound via the `sg_apply_bindings` call (technically
        you can bind an unsealed resource, but this will cause the following
        sg_draw/sg_dispatch calls to be silently ignored).

        Once a resource has been sealed it can no longer be updated with CPU
        data, e.g. it's not possible to transition a resource back from
        'valid' to 'unsealed' resource state.

    ON COPYING DATA BETWEEN RESOURCES
    =================================
    NOTE: all `sg_copy_*` functions must be called outside passes!

    To copy data between buffers, call `sg_copy_buffer_to_buffer()`.

        ```c
        sg_copy_buffer_to_buffer(&(sg_copy_buffer_to_buffer_desc){
            .src = {
                .buffer = src_buffer,
                .offset = src_offset_in_bytes,
            },
            .dst = {
                .buffer = dst_buffer,
                .offset = dst_offset_in_bytes,
            },
            .size = copy_size_in_bytes,
        });
        ```

    The source buffer must have been created with `.usage.copy_src = true`,
    and the destination buffer with `.usage.copy_dst = true`:

        ```c
        sg_buffer src_buf = sg_make_buffer(&(sg_buffer_desc){
            .usage = {
                .vertex_buffer = true,
                .copy_src = true,
            },
            .data = { ... },
        });

        sg_buffer dst_buf = sg_make_buffer(&(sg_buffer_desc){
            .usage = {
                .vertex_buffer = true,
                .copy_dst = true,
            },
            .size = ...,
        });
        ```

    To copy data from a buffer into an image, call `sg_copy_buffer_to_image`:

        ```c
        sg_copy_buffer_to_image(&(sg_copy_buffer_to_image_desc){
            // source buffer and image data layout
            .src = {
                .buffer = src_buf,
                .offset = offset_in_bytes,
                .bytes_per_row = ...,
                .bytes_per_slice = ...,
            },
            // destination image, miplevel and location
            .dst = {
                .image = dst_img,
                .mip_level = ...,
                .x = ...,
                .y = ...,
                .slice = ...,
            },
            // size of region to copy in pixels
            .size = {
                .width = ...,
                .height = ...,
                .num_slices = ...,
            },
        });
        ```

    To copy data between two images, call `sg_copy_image_to_image`:

        ```c
        sg_copy_image_to_image(&(sg_copy_image_to_image_desc){
            .src = {
                .image = src_img,
                .mip_level = ...,
                .x = ...,
                .y = ...,
                .slice = ...,
            },
            .dst = {
                .image = dst_img,
                .mip_level = ...,
                .x = ...,
                .y = ...,
                .slice = ...,
            },
            .size = {
                .width = ...,
                .height = ...,
                .num_slices = ...,
            },
        });
        ```

    For detailed information on the parameter structs `sg_copy_buffer_to_buffer_desc`,
    `sg_copy_buffer_to_image_desc` and `sg_copy_image_to_image_desc` (especially how
    default values are populated), see the struct documentation headers.

    Copying between resources comes with a lot of caveats caused by backend 3D API
    restrictions (alignments, valid resource types, etc...). These detailed
    requirements are listed in the struct documentation below, but for portable
    code you'll at least need to be aware of the following 'dynamic' restrictions
    that only trigger a validation check on certain backends:

    - D3D11 does not support copying from D3D buffers into textures, this means
      that sg_copy_buffer_to_image() is restricted to staging buffers as source
      (created with .usage.staging_buffer) - e.g. on the D3D11 backend,
      sg_copy_buffer_to_image() is *only* useful for uploading CPU-side data into
      images. To check for this restriction at runtime, look at the feature flag
      `sg_features.copy_buffer_to_image_relaxed_buffer_type`.  When this is true,
      sg_copy_buffer_to_image() supports copying from regular non-staging buffer
      types, when false, only `.usage.staging_buffer` buffers are supported.
    - WebGPU requires `sg_copy_buffer_to_image_desc.src.bytes_per_row` to be
      a multiple-of-256 when copying from a non-staging buffer (e.g. regular
      GPU buffers like storage buffers). To check for this restriction at runtime,
      look at the feature flag `sg_features.copy_buffer_to_image_relaxed_bytes_per_row`.
      When true, the multiple-of-256 bytes restriction does not apply for source
      buffers of any type. When false, the restriction applies for non-staging
      buffers.
    - WebGL2 has a restriction that a copy into a buffer with `.usage.index_buffer`
      can only happen from a compatible source buffer which also must contain
      index data (e.g. the source buffer must have been created with either
      `.usage.index_buffer` or the special `.usage.staging_index_buffer`).
      This restriction is gated by the common feature flag
      `sg_features.separate_buffer_types` which also prevents 'multi-usage'
      buffers (like combined vertex- and index-buffers).
    - Also on WebGL2 and for the same reason, attempting to copy from an
      index buffer into an image via `sg_copy_buffer_to_image` is prohibited
    - On the Apple GL/GLES3 backends, when calling `sg_copy_buffer_to_image()`
      from a non-staging buffer, the source buffer offset is ignored because
      of a GL driver bug (which is unlikely to be fixed because
      GL on macOS is long deprecated), sokol_gfx.h will log a one-time message
      when the bug would be triggered. For copying from staging buffers, the
      offset works because of a special workaround in the sokol-gfx GL backend
      (staging buffers are actually heap memory allocations).
    - On GL versions < 4.3 and GLES version < 3.2, copying from image to image
      is only possible when the pixel format is renderable.


    ON UPLOADING PERSISTENT DATA INTO RESOURCES
    ===========================================
    To upload CPU-side data into buffers and images (for instance to manage
    a dynamic texture atlas), first write the data into a 'staging buffer'
    with a `sg_write_buffer_transient()` call, and then copy the data
    into the destination resource via `sg_copy_buffer_to_buffer()` or
    `sg_copy_buffer_to_image()`.

    Create the staging buffer with the usage flags `.staging_buffer`, `.write_transient`
    and `.copy_src`, this is the same no matter if the destination is a buffer
    or image:

        ```c
        sg_buffer staging_buf = sg_make_buffer(&(sg_buffer_desc){
            .usage = {
                .staging_buffer = true,
                .write_transient = true,
                .copy_src = true,
            },
            .size = ...,
        });
        ```
    The destination resource must be created with the additional usage flag
    `.copy_dst`, e.g. for a destination buffer used as vertex buffer:

        ```c
        sg_buffer dst_buf = sg_make_buffer(&(sg_buffer_desc){
            .usage = {
                .vertex_buffer = true,
                .copy_dst = true,
            },
            .size = ...,
        });
        ```

    ...now first write the data into the staging buffer via a regular
    sg_write_buffer_transient() call:

        ```c
        sg_write_buffer_transient(&(sg_write_buffer_desc){
            .src.data = { .ptr = ..., .size = ... },
            .dst.buffer = staging_buf,
        });
        ```

    You can do multiple sg_write_buffer_transient() calls to the same
    buffer in a frame, but *only* until the first `sg_copy_*` call
    in the same frame using this buffer as source.

    Next, *outside* a pass, call sg_copy_buffer_to_buffer to copy the
    data from the transient staging buffer into the 'persistent' destination
    buffer:

        ```c
        sg_copy_buffer_to_buffer(&(sg_copy_buffer_to_buffer_desc){
            .src = {
                .buffer = staging_buf,
                .offset = ...,
            },
            .dst = {
                .buffer = dst_buf,
                .offset = ...,
            },
            .size = ...,
        });
        ```

    For images the process is similar: the destination image must be created
    with `usage.copy_dst`:

        ```c
        sg_image dst_img = sg_make_image(&(sg_image_desc){
            .usage = {
                .copy_dst = true,
            },
            .width = ...,
            .height = ...,
            .pixel_format = ...,
        });
        ```

    ...then copy a pixel region from the source buffer into the destination
    image (note that you probably want to provide explicit bytes_per_row and
    bytes_per_slice values for the source data instead of relying on sokol-gfx
    filling in the defaults because the default values assume that the entire
    mip level is copied):

        ```c
        sg_copy_buffer_to_image(&(sg_copy_buffer_to_image_desc){
            // source buffer and image data layout
            .src = {
                .buffer = staging_buf,
                .offset = offset_in_bytes,
                .bytes_per_row = ...,
                .bytes_per_slice = ...,
            },
            // destination image, miplevel and location
            .dst = {
                .image = dst_img,
                .mip_level = ...,
                .x = ...,
                .y = ...,
                .slice = ...,
            },
            // size of region to copy in pixels
            .size = {
                .width = ...,
                .height = ...,
                .num_slices = ...,
            },
        });
        ```

    Alternatively uploading data persistently into images can also
    be performed via a combination of `sg_write_image_transient()` followed
    by a `sg_copy_image_to_image()` call. Uploading through a staging
    buffer is recommended though because it is more flexible and may
    be more efficient on some backend 3D APIs.


    ON STORAGE BUFFERS
    ==================
    The two main purposes of storage buffers are:

        - to be populated by compute or fragment shaders with dynamically
          generated data
        - for providing random-access data to all shader stages

    Storage buffers can be used to pass large amounts of random-access structured
    data from the CPU side to the shaders. They are similar to data textures, but are
    more convenient to use both on the CPU and shader side since they can be accessed
    in shaders as a 1-dimensional array of struct items.

    Storage buffers are *NOT* supported on the following platform/backend combos:

    - macOS+GL (because storage buffers require GL 4.3, while macOS only goes up to GL 4.1)
    - platforms which only support a GLES3.0 context (WebGL2 and iOS)

    To use storage buffers, the following steps are required:

        - write a shader which uses storage buffers (vertex-shaders can only
          read from storage buffers, while compute- and fragment-shaders can both
          read and write storage buffers)
        - create one or more storage buffers via sg_make_buffer() with the
          `.usage.storage_buffer = true`, and matching storage buffer views
          via `sg_make_view()` (a storage buffer view can define an offset
          into a storage buffer)
        - when creating a shader via sg_make_shader(), populate the sg_shader_desc
          struct with binding info (when using sokol-shdc, this step will be taken care
          of automatically)
            - which storage buffer bind slots on the vertex-, fragment- or compute-stage
              are occupied
            - whether the storage buffer on that bind slot is readonly (readonly
              bindings are required for vertex-shaders, and in fragment- and compute-
              shaders the readonly flag is used to control hazard tracking in some
              3D backends)
        - when calling sg_apply_bindings(), apply the matching bind slots with the previously
          created storage buffer views
        - ...and that's it.

    For more details, see the following backend-agnostic sokol samples:

    - simple vertex pulling from a storage buffer:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/vertexpull-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/vertexpull-sapp.glsl
    - instanced rendering via storage buffers (vertex- and instance-pulling):
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/instancing-pull-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/instancing-pull-sapp.glsl
    - storage buffers both on the vertex- and fragment-stage:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/sbuftex-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/sbuftex-sapp.glsl
    - the Ozz animation sample rewritten to pull all rendering data from storage buffers:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/ozz-storagebuffer-sapp.cc
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/ozz-storagebuffer-sapp.glsl
    - the instancing sample modified to use compute shaders:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/instancing-compute-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/instancing-compute-sapp.glsl
    - the Compute Boids sample ported to sokol-gfx:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/computeboids-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/computeboids-sapp.glsl
    - writing to a storage buffer from a fragment shader:
        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/histogram-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/histogram-sapp.glsl

    ...also see the following backend-specific vertex pulling samples (those also don't use sokol-shdc):

    - D3D11: https://github.com/floooh/sokol-samples/blob/master/d3d11/vertexpulling-d3d11.c
    - desktop GL: https://github.com/floooh/sokol-samples/blob/master/glfw/vertexpulling-glfw.c
    - Metal: https://github.com/floooh/sokol-samples/blob/master/metal/vertexpulling-metal.c
    - WebGPU: https://github.com/floooh/sokol-samples/blob/master/wgpu/vertexpulling-wgpu.c

    ...and the backend specific compute shader samples:

    - D3D11: https://github.com/floooh/sokol-samples/blob/master/d3d11/instancing-compute-d3d11.c
    - desktop GL: https://github.com/floooh/sokol-samples/blob/master/glfw/instancing-compute-glfw.c
    - Metal: https://github.com/floooh/sokol-samples/blob/master/metal/instancing-compute-metal.c
    - WebGPU: https://github.com/floooh/sokol-samples/blob/master/wgpu/instancing-compute-wgpu.c

    Storage buffer shader authoring caveats when using sokol-shdc:

        - declare a read-only storage buffer interface block with `layout(binding=N) readonly buffer [name] { ... }`
          (where 'N' is the index in `sg_bindings.storage_buffers[N]`)
        - ...or a read/write storage buffer interface block with `layout(binding=N) buffer [name] { ... }`
        - declare a struct which describes a single array item in the storage buffer interface block
        - only put a single flexible array member into the storage buffer interface block

    E.g. a complete example in 'sokol-shdc GLSL':

        ```glsl
        @vs
        // declare a struct:
        struct sb_vertex {
            vec3 pos;
            vec4 color;
        }
        // declare a buffer interface block with a single flexible struct array:
        layout(binding=0) readonly buffer vertices {
            sb_vertex vtx[];
        }
        // in the shader function, access the storage buffer like this:
        void main() {
            vec3 pos = vtx[gl_VertexIndex].pos;
            ...
        }
        @end
        ```

    In a compute (or fragment) shader you can read and write the same item in the same
    storage buffer (but you'll have to be careful for random access since
    many threads of the same shader function run in parallel):

        @cs
        struct sb_item {
            vec3 pos;
            vec3 vel;
        }
        layout(binding=0) buffer items_ssbo {
            sb_item items[];
        }
        layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
        void main() {
            uint idx = gl_GlobalInvocationID.x;
            vec3 pos = items[idx].pos;
            ...
            items[idx].pos = pos;
        }
        @end

    When writing to storage buffers in fragment shaders, the following additional
    restrictions apply:

    A storage buffer that's written to in a fragment shader cannot be used
    in another role in the same render pass, e.g. as vertex-, index- or indirect-buffer,
    or bound as a readonly storage buffer. This means that writing to a storage
    buffer in one draw call, and then reading the results back in another draw
    call must happen in separate render passes (in compute passes this restriction
    does not apply, you can mix read/write and readonly access to the same resource
    in compute passes, but not in render passes).

    Backend-specific storage-buffer caveats (not relevant when using sokol-shdc):

        D3D11:
            - storage buffers are created as 'raw' Byte Address Buffers
              (https://learn.microsoft.com/en-us/windows/win32/direct3d11/overviews-direct3d-11-resources-intro#raw-views-of-buffers)
            - in HLSL, use a ByteAddressBuffer for readonly access of the buffer content:
              (https://learn.microsoft.com/en-us/windows/win32/direct3dhlsl/sm5-object-byteaddressbuffer)
            - ...or RWByteAddressBuffer for read/write access:
              (https://learn.microsoft.com/en-us/windows/win32/direct3dhlsl/sm5-object-rwbyteaddressbuffer)
            - readonly-storage buffers and textures are both bound as 'shader-resource-view' and
              share the same bind slots (declared as `register(tN)` in HLSL, where N must be in the range 0..31)
            - read/write storage buffers and storage images in compute shaders are bound as 'unordered-access-view'
              (declared as `register(uN)` in HLSL where N is in the range 0..31 on Feature Level 11.1
              devices and 0..7 on Feature Level 11.0 devices)
            - read/write storage buffers in fragment shaders are also bound as 'unordered-access-view'
              (declared as `register(uN)` in HLSL where N must not collide with color attachment
              'bind slots', e.g. when the fragment shader uses 4 color attachments, the UAV bind slots
              must start at 4: `register(u4..u31)`)

        Metal:
            - in Metal there is no internal difference between vertex-, uniform- and
              storage-buffers, all are bound to the same 'buffer bind slots' with the
              following reserved ranges:
                - vertex shader stage:
                    - uniform buffers: slots 0..7
                    - storage buffers: slots 8..15
                    - vertex buffers: slots 15..23
                - fragment shader stage:
                    - uniform buffers: slots 0..7
                    - storage buffers: slots 8..15
            - this means in MSL, storage buffer bindings start at [[buffer(8)]] both in
              the vertex and fragment stage

        GL:
            - the GL backend doesn't use name-lookup to find storage buffer bindings, this
              means you must annotate buffers with `layout(std430, binding=N)` in GLSL
            - ...where N is 0..sg_limits.max_storage_buffer_bindings_per_stage.

        WebGPU:
            - in WGSL, textures, samplers and storage buffers all use a shared
              bindspace across all shader stages on bindgroup 1:

              `@group(1) @binding(0..127)`

    ON STORAGE IMAGES:
    ==================
    To write pixel data to texture objects in compute shaders, first an image
    object must be created with `storage_image usage`:

        sg_image storage_image = sg_make_image(&(sg_image_desc){
            .usage.storage_image = true,
            .width = ...,
            .height = ...,
            .pixel_format = ...,
        });

    Next a storage-image-view object is required which also allows to pick
    a specific mip-level or slice for the compute-shader to access:

        sg_view simg_view = sg_make_view(&(sg_view_desc){
            .storage_image = {
                .image = storage_image,
                .mip_level = ...,
                .slice = ...
            },
        });

    Finally 'bind' the storage-image-view via a regular sg_apply_bindings() call
    inside a compute pass:

        sg_begin_pass(&(sg_pass){ .compute = true });
        sg_apply_pipeline(...);
        sg_apply_bindings(&(sg_bindings){
            .views[VIEW_simg] = simg_view,
        });
        sg_dispatch(...);
        sg_end_pass();

    Currently, storage images can only be used with `readwrite` or `writeonly` access in
    shaders. For readonly access use a regular texture binding instead.

    For an example of using storage images in compute shaders see imageblur-sapp:

        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/imageblur-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/imageblur-sapp.glsl


    ON INDIRECT DRAW AND DISPATCH
    =============================
    On backends with compute support, indirect draw and dispatch allows a GPU
    buffer to provide the arguments for a single draw- or dispatch-call.

    Usually a compute shader writes the draw/dispatch args. This lets the GPU
    decide how much work to do without a round trip to the CPU. For instance,
    a compute shader can cull objects and write the number of visible objects
    into the instance count of a draw call.

    First, create a buffer with `usage.indirect_buffer`. If a compute shader
    writes the arguments, also set `usage.storage_buffer`. The size of the
    buffer must be a multiple of 4 and large enough for all argument sets.

    Sokol-gfx provides 'reference structs' for the different argument sets:

        - sg_draw_indirect_args: for non-indexed draws
        - sg_draw_indirect_indexed_args: for indexed draws
        - sg_dispatch_indirect_args: for compute dispatches

    For instance to create an indirect buffer which will be populated
    by a compute shader and which holds a single argument set for
    an indexed draw-call:

        sg_buffer buf = sg_make_buffer(&(sg_buffer_desc){
            .usage = {
                .indirect_buffer = true,
                .storage_buffer = true,
            },
            .size = sizeof(sg_draw_indirect_indexed_args),
        });

    In the shader, declare a matching struct, e.g. for the
    `sg_draw_indirect_indexed_args` used above:

        struct draw_args {
            uint num_elements;
            uint num_instances;
            uint base_element;
            int base_vertex;
            uint base_instance;
        };
        layout(binding=0) buffer cs_args { draw_args args[]; };

    After populating the draw args in a compute pass, call sg_draw_indirect()
    in a render pass instead of sg_draw():

        sg_begin_pass(...);
        sg_apply_pipeline(pip);
        sg_apply_bindings(...);
        sg_apply_uniforms(...);
        sg_draw_indirect(buf, offset);
        sg_end_pass();

    NOTE: the pipeline object's `sg_pipeline_desc.index_type` decides
    whether indexed- or non-indexed draw argument layout is expected.

    ...or to issue a dispatch, call sg_dispatch_indirect():

        sg_begin_pass(&(sg_pass){ .compute = true });
        sg_apply_pipeline(pip);
        sg_apply_bindings(...);
        sg_dispatch_indirect(buf, offset);
        sg_end_pass();

    The offset is a byte offset into the indirect-buffer to the start of the
    draw- or dispatch-arguments and must be a multiple of 4.

    One sg_draw_indirect() or sg_dispatch_indirect() call reads exactly one
    set of arguments (i.e. sokol-gfx does not support 'multi-draw-indirect').

    Zero counts in the argument sets are allowed and will cause the GPU
    to skip the draw- or dispatch-call.

    The following restrictions are checked by the validation layer:

        - sg_draw_indirect() can only be called in a render pass,
          and sg_dispatch_indirect() only in a compute pass
        - the buffer must have `.usage.indirect_buffer`
        - writing an indirect buffer via a fragment shader cannot
          happen in the same render pass the same indirect buffer is
          used in a sg_draw_indirect() call
        - in a compute pass, an indirect buffer cannot be used in
          an sg_dispatch_indirect() call while it is also bound as
          a read/write storage buffer (a read-only storage buffer binding
          is fine)
        - a write-transient indirect buffer must have been populated
          in the same frame and before it is used in an sg_draw_indirect()
          or sg_dispatch_indirect() call

    The following draw/dispatch-arguments restrictions can *NOT* be
    checked by the sokol-gfx validation layer and may result in
    undefined GPU behaviour:

        - the index and vertex ranges must be inside the bound
          vertex- and index-buffers
        - the dispatch workgroup counts must be less than 65536

    Portability caveats:

        - a base_instance value other than 0 needs
          `sg_features.draw_indirect_base_instance`. This is always false
          on GLES3, false on GL < 4.3, optional on WebGPU and Vulkan and
          always true on D3D11 and Metal.
        - an indexed sg_draw_indirect() with sg_bindings.index_buffer_offset != 0
          needs `sg_features.draw_indirect_index_buffer_offset`. This is
          always false on GL/GLES and true on all other backends. As a
          workaround, use the base_element indirect draw arg to select
          the start index.
        - in shader code, the instance-id (e.g. gl_InstanceIndex) differs
          between backends on whether base_instance is included or not:
          on Metal, WebGPU and Vulkan the base_instance is included,
          on GL and D3D11 the shader instance-id is always zero-based

    For an example, see the draw-indirect-sapp sample:

        - C code: https://github.com/floooh/sokol-samples/blob/master/sapp/draw-indirect-sapp.c
        - shader: https://github.com/floooh/sokol-samples/blob/master/sapp/draw-indirect-sapp.glsl


    TRACE HOOKS:
    ============
    sokol_gfx.h optionally allows to install "trace hook" callbacks for
    each public API functions. When a public API function is called, and
    a trace hook callback has been installed for this function, the
    callback will be invoked with the parameters and result of the function.
    This is useful for things like debugging- and profiling-tools, or
    keeping track of resource creation and destruction.

    To use the trace hook feature:

    --- Define SOKOL_TRACE_HOOKS before including the implementation.

    --- Setup an sg_trace_hooks structure with your callback function
        pointers (keep all function pointers you're not interested
        in zero-initialized), optionally set the user_data member
        in the sg_trace_hooks struct.

    --- Install the trace hooks by calling sg_install_trace_hooks(),
        the return value of this function is another sg_trace_hooks
        struct which contains the previously set of trace hooks.
        You should keep this struct around, and call those previous
        functions pointers from your own trace callbacks for proper
        chaining.

    As an example of how trace hooks are used, have a look at the
    imgui/sokol_gfx_imgui.h header which implements a realtime
    debugging UI for sokol_gfx.h on top of Dear ImGui.


    MEMORY ALLOCATION OVERRIDE
    ==========================
    You can override the memory allocation functions at initialization time
    like this:

        void* my_alloc(size_t size, void* user_data) {
            return malloc(size);
        }

        void my_free(void* ptr, void* user_data) {
            free(ptr);
        }

        ...
            sg_setup(&(sg_desc){
                // ...
                .allocator = {
                    .alloc_fn = my_alloc,
                    .free_fn = my_free,
                    .user_data = ...,
                }
            });
        ...

    If no overrides are provided, malloc and free will be used.

    This only affects memory allocation calls done by sokol_gfx.h
    itself though, not any allocations in OS libraries.


    ERROR REPORTING AND LOGGING
    ===========================
    To get any logging information at all you need to provide a logging callback in the setup call
    the easiest way is to use sokol_log.h:

        #include "sokol_log.h"

        sg_setup(&(sg_desc){ .logger.func = slog_func });

    To override logging with your own callback, first write a logging function like this:

        void my_log(const char* tag,                // e.g. 'sg'
                    uint32_t log_level,             // 0=panic, 1=error, 2=warn, 3=info
                    uint32_t log_item_id,           // SG_LOGITEM_*
                    const char* message_or_null,    // a message string, may be nullptr in release mode
                    uint32_t line_nr,               // line number in sokol_gfx.h
                    const char* filename_or_null,   // source filename, may be nullptr in release mode
                    void* user_data)
        {
            ...
        }

    ...and then setup sokol-gfx like this:

        sg_setup(&(sg_desc){
            .logger = {
                .func = my_log,
                .user_data = my_user_data,
            }
        });

    The provided logging function must be reentrant (e.g. be callable from
    different threads).

    If you don't want to provide your own custom logger it is highly recommended to use
    the standard logger in sokol_log.h instead, otherwise you won't see any warnings or
    errors.


    COMMIT LISTENERS
    ================
    It's possible to hook callback functions into sokol-gfx which are called from
    inside sg_commit() in unspecified order. This is mainly useful for libraries
    that build on top of sokol_gfx.h to be notified about the end/start of a frame.

    To add a commit listener, call:

        static void my_commit_listener(void* user_data) {
            ...
        }

        bool success = sg_add_commit_listener((sg_commit_listener){
            .func = my_commit_listener,
            .user_data = ...,
        });

    The function returns false if the internal array of commit listeners is full,
    or the same commit listener had already been added.

    If the function returns true, my_commit_listener() will be called each frame
    from inside sg_commit().

    By default, 1024 distinct commit listeners can be added, but this number
    can be tweaked in the sg_setup() call:

        sg_setup(&(sg_desc){
            .max_commit_listeners = 2048,
        });

    An sg_commit_listener item is equal to another if both the function
    pointer and user_data field are equal.

    To remove a commit listener:

        bool success = sg_remove_commit_listener((sg_commit_listener){
            .func = my_commit_listener,
            .user_data = ...,
        });

    ...where the .func and .user_data field are equal to a previous
    sg_add_commit_listener() call. The function returns true if the commit
    listener item was found and removed, and false otherwise.


    RESOURCE CREATION AND DESTRUCTION IN DETAIL
    ===========================================
    The 'vanilla' way to create resource objects is with the 'make functions':

        sg_buffer sg_make_buffer(const sg_buffer_desc* desc)
        sg_image sg_make_image(const sg_image_desc* desc)
        sg_sampler sg_make_sampler(const sg_sampler_desc* desc)
        sg_shader sg_make_shader(const sg_shader_desc* desc)
        sg_pipeline sg_make_pipeline(const sg_pipeline_desc* desc)
        sg_view sg_make_view(const sg_view_desc* desc)

    This will result in one of three cases:

        1. The returned handle is invalid. This happens when there are no more
           free slots in the resource pool for this resource type. An invalid
           handle is associated with the INVALID resource state, for instance:

                sg_buffer buf = sg_make_buffer(...)
                if (sg_query_buffer_state(buf) == SG_RESOURCESTATE_INVALID) {
                    // buffer pool is exhausted
                }

        2. The returned handle is valid, but creating the underlying resource
           has failed for some reason. This results in a resource object in the
           FAILED state. The reason *why* resource creation has failed differ
           by resource type. Look for log messages with more details. A failed
           resource state can be checked with:

                sg_buffer buf = sg_make_buffer(...)
                if (sg_query_buffer_state(buf) == SG_RESOURCESTATE_FAILED) {
                    // creating the resource has failed
                }

        3. And finally, if everything goes right, the returned resource is
           in resource state VALID and ready to use. This can be checked
           with:

                sg_buffer buf = sg_make_buffer(...)
                if (sg_query_buffer_state(buf) == SG_RESOURCESTATE_VALID) {
                    // creating the resource has succeeded
                }

    When calling the 'make functions', the created resource goes through a number
    of states:

        - INITIAL: the resource slot associated with the new resource is currently
          free (technically, there is no resource yet, just an empty pool slot)
        - ALLOC: a handle for the new resource has been allocated, this just means
          a pool slot has been reserved.
        - VALID or FAILED: in VALID state any 3D API backend resource objects have
          been successfully created, otherwise if anything went wrong, the resource
          will be in FAILED state.

    Sometimes it makes sense to first grab a handle, but initialize the
    underlying resource at a later time. For instance when loading data
    asynchronously from a slow data source, you may know what buffers and
    textures are needed at an early stage of the loading process, but actually
    loading the buffer or texture content can only be completed at a later time.

    For such situations, sokol-gfx resource objects can be created in two steps.
    You can allocate a handle upfront with one of the 'alloc functions':

        sg_buffer sg_alloc_buffer(void)
        sg_image sg_alloc_image(void)
        sg_sampler sg_alloc_sampler(void)
        sg_shader sg_alloc_shader(void)
        sg_pipeline sg_alloc_pipeline(void)
        sg_view sg_alloc_view(void)

    This will return a handle with the underlying resource object in the
    ALLOC state:

        sg_image img = sg_alloc_image();
        if (sg_query_image_state(img) == SG_RESOURCESTATE_ALLOC) {
            // allocating an image handle has succeeded, otherwise
            // the image pool is full
        }

    Such an 'incomplete' handle can be used in most sokol-gfx rendering functions
    without doing any harm, sokol-gfx will simply skip any rendering operation
    that involve resources which are not in VALID state.

    At a later time (for instance once the texture has completed loading
    asynchronously), the resource creation can be completed by calling one of
    the 'init functions', those functions take an existing resource handle and
    'desc struct':

        void sg_init_buffer(sg_buffer buf, const sg_buffer_desc* desc)
        void sg_init_image(sg_image img, const sg_image_desc* desc)
        void sg_init_sampler(sg_sampler smp, const sg_sampler_desc* desc)
        void sg_init_shader(sg_shader shd, const sg_shader_desc* desc)
        void sg_init_pipeline(sg_pipeline pip, const sg_pipeline_desc* desc)
        void sg_init_view(sg_view view, const sg_view_desc* desc)

    The init functions expect a resource in ALLOC state, and after the function
    returns, the resource will be either in VALID or FAILED state. Calling
    an 'alloc function' followed by the matching 'init function' is fully
    equivalent with calling the 'make function' alone.

    Destruction can also happen as a two-step process. The 'uninit functions'
    will put a resource object from the VALID or FAILED state back into the
    ALLOC state:

        void sg_uninit_buffer(sg_buffer buf)
        void sg_uninit_image(sg_image img)
        void sg_uninit_sampler(sg_sampler smp)
        void sg_uninit_shader(sg_shader shd)
        void sg_uninit_pipeline(sg_pipeline pip)
        void sg_uninit_view(sg_view view)

    Calling the 'uninit functions' with a resource that is not in the VALID or
    FAILED state is a no-op.

    To finally free the pool slot for recycling call the 'dealloc functions':

        void sg_dealloc_buffer(sg_buffer buf)
        void sg_dealloc_image(sg_image img)
        void sg_dealloc_sampler(sg_sampler smp)
        void sg_dealloc_shader(sg_shader shd)
        void sg_dealloc_pipeline(sg_pipeline pip)
        void sg_dealloc_view(sg_view view)

    Calling the 'dealloc functions' on a resource that's not in ALLOC state is
    a no-op, but will generate a warning log message.

    Calling an 'uninit function' and 'dealloc function' in sequence is equivalent
    with calling the associated 'destroy function':

        void sg_destroy_buffer(sg_buffer buf)
        void sg_destroy_image(sg_image img)
        void sg_destroy_sampler(sg_sampler smp)
        void sg_destroy_shader(sg_shader shd)
        void sg_destroy_pipeline(sg_pipeline pip)
        void sg_destroy_view(sg_view view)

    The 'destroy functions' can be called on resources in any state and generally
    do the right thing (for instance if the resource is in ALLOC state, the destroy
    function will be equivalent to the 'dealloc function' and skip the 'uninit part').

    And finally to close the circle, the 'fail functions' can be called to manually
    put a resource in ALLOC state into the FAILED state:

        sg_fail_buffer(sg_buffer buf)
        sg_fail_image(sg_image img)
        sg_fail_sampler(sg_sampler smp)
        sg_fail_shader(sg_shader shd)
        sg_fail_pipeline(sg_pipeline pip)
        sg_fail_view(sg_view view)

    This is recommended if anything went wrong outside of sokol-gfx during asynchronous
    resource setup (for instance a file loading operation failed). In this case,
    the 'fail function' should be called instead of the 'init function'.

    Calling a 'fail function' on a resource that's not in ALLOC state is a no-op,
    but will generate a warning log message.

    NOTE: that two-step resource creation usually only makes sense for buffers,
    images and views, but not for samplers, shaders or pipelines. Most notably, trying
    to create a pipeline object with a shader that's not in VALID state will
    trigger a validation layer error, or if the validation layer is disabled,
    result in a pipeline object in FAILED state.


    WEBGPU CAVEATS
    ==============
    For a general overview and design notes of the WebGPU backend see:

        https://floooh.github.io/2023/10/16/sokol-webgpu.html

    In general, don't expect an automatic speedup when switching from the WebGL2
    backend to the WebGPU backend. Some WebGPU functions currently actually
    have a higher CPU overhead than similar WebGL2 functions, leading to the
    paradoxical situation that some WebGPU code may be slower than similar WebGL2
    code.

    - when writing WGSL shader code by hand, a specific bind-slot convention
      must be used:

      All uniform block structs must use `@group(0)` and bindings in the
      range 0..15

        @group(0) @binding(0..15)

      All textures, samplers, storage-buffers and storage-images must use `@group(1)`
      and bindings must be in the range 0..127:

        @group(1) @binding(0..127)

      Note that the number of texture, sampler, storage-buffer storage-image bindings
      is still limited despite the large bind range:

        - up to 16 textures and sampler across all shader stages
        - up to 8 storage buffers across all shader stages
        - up to 4 storage images on the compute shader stage

      If you use sokol-shdc to generate WGSL shader code, you don't need to worry
      about the above binding conventions since sokol-shdc will allocate
      the WGSL bindslots).

    - The sokol-gfx WebGPU backend uses the sg_desc.uniform_buffer_size item
      to allocate a single per-frame uniform buffer which must be big enough
      to hold all data written by sg_apply_uniforms() during a single frame,
      including a worst-case 256-byte alignment (e.g. each sg_apply_uniform
      call will cost at least 256 bytes of uniform buffer size). The default size
      is 4 MB, which is enough for 16384 sg_apply_uniform() calls per
      frame (assuming the uniform data 'payload' is less than 256 bytes
      per call). These rules are the same as for the Metal backend, so if
      you are already using the Metal backend you'll be fine.

    - sg_apply_bindings(): the sokol-gfx WebGPU backend implements a bindgroup
      cache to prevent excessive creation and destruction of BindGroup objects
      when calling sg_apply_bindings(). The number of slots in the bindgroups
      cache is defined in sg_desc.wgpu.bindgroups_cache_size when calling
      sg_setup. The cache size must be a power-of-2 number, with the default being
      1024. The bindgroups cache behaviour can be observed by calling the new
      function sg_query_stats(), where the following struct items are
      of interest:

        .wgpu.num_bindgroup_cache_hits
        .wgpu.num_bindgroup_cache_misses
        .wgpu.num_bindgroup_cache_collisions
        .wgpu_num_bindgroup_cache_invalidates
        .wgpu.num_bindgroup_cache_vs_hash_key_mismatch

      The value to pay attention to is `.wgpu.num_bindgroup_cache_collisions`,
      if this number is consistently higher than a few percent of the
      .wgpu.num_set_bindgroup value, it might be a good idea to bump the
      bindgroups cache size to the next power-of-2.

    - sg_apply_viewport(): WebGPU currently has a unique restriction that viewport
      rectangles must be contained entirely within the framebuffer. As a shitty
      workaround sokol_gfx.h will clip incoming viewport rectangles against
      the framebuffer, but this will distort the clipspace-to-screenspace mapping.
      There's no proper way to handle this inside sokol_gfx.h, this must be fixed
      in a future WebGPU update (see: https://github.com/gpuweb/gpuweb/issues/373
      and https://github.com/gpuweb/gpuweb/pull/5025)

    - The sokol shader compiler generally adds `diagnostic(off, derivative_uniformity);`
      into the WGSL output. Currently only the Chrome WebGPU implementation seems
      to recognize this.

    - Likewise, the following sokol-gfx pixel formats are not supported in WebGPU:
      R16, R16SN, RG16, RG16SN, RGBA16, RGBA16SN.
      Unlike unsupported vertex formats, unsupported pixel formats can be queried
      in cross-backend code via sg_query_pixelformat() though.

    - The Emscripten WebGPU shim currently doesn't support the Closure minification
      post-link-step (e.g. currently the emcc argument '--closure 1' or '--closure 2'
      will generate broken Javascript code.

    - sokol-gfx requires the WebGPU device feature `depth32float-stencil8` to be enabled
      (this should be widely supported)

    - sokol-gfx expects that the WebGPU device feature `float32-filterable` to *not* be
      enabled (since this would exclude all iOS devices)


    LICENSE
    =======
    zlib/libpng license

    Copyright (c) 2018 Andre Weissflog

    This software is provided 'as-is', without any express or implied warranty.
    In no event will the authors be held liable for any damages arising from the
    use of this software.

    Permission is granted to anyone to use this software for any purpose,
    including commercial applications, and to alter it and redistribute it
    freely, subject to the following restrictions:

        1. The origin of this software must not be misrepresented; you must not
        claim that you wrote the original software. If you use this software in a
        product, an acknowledgment in the product documentation would be
        appreciated but is not required.

        2. Altered source versions must be plainly marked as such, and must not
        be misrepresented as being the original software.

        3. This notice may not be removed or altered from any source
        distribution.

*/

#module_parameters(DEBUG := false, USE_GL := false, USE_DLL := false);

#scope_export;

#if OS == .WINDOWS {
    #if USE_DLL {
        #if USE_GL {
            #system_library,link_always "gdi32"; #system_library,link_always "dxguid"; #system_library,link_always "user32"; #system_library,link_always "shell32";
            #if  DEBUG { sokol_gfx_clib :: #library "sokol_gfx_windows_x64_gl_debug";   }
            else       { sokol_gfx_clib :: #library "sokol_gfx_windows_x64_gl_release"; }
        } else {
            #system_library,link_always "gdi32"; #system_library,link_always "dxguid"; #system_library,link_always "user32"; #system_library,link_always "shell32"; #system_library,link_always "d3d11";
            #if  DEBUG { sokol_gfx_clib :: #library "sokol_gfx_windows_x64_d3d11_debug";   }
            else       { sokol_gfx_clib :: #library "sokol_gfx_windows_x64_d3d11_release"; }
        }
    } else {
        #if USE_GL {
            #system_library,link_always "gdi32"; #system_library,link_always "dxguid"; #system_library,link_always "user32"; #system_library,link_always "shell32";
            #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_windows_x64_gl_debug";   }
            else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_windows_x64_gl_release"; }
        } else {
            #system_library,link_always "gdi32"; #system_library,link_always "dxguid"; #system_library,link_always "user32"; #system_library,link_always "shell32"; #system_library,link_always "d3d11";
            #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_windows_x64_d3d11_debug";   }
            else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_windows_x64_d3d11_release"; }
        }
    }
}
else #if OS == .MACOS {
    #if USE_DLL {
             #if  USE_GL && CPU == .ARM64 &&  DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_arm64_gl_debug.dylib"; }
        else #if  USE_GL && CPU == .ARM64 && !DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_arm64_gl_release.dylib"; }
        else #if  USE_GL && CPU == .X64   &&  DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_x64_gl_debug.dylib"; }
        else #if  USE_GL && CPU == .X64   && !DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_x64_gl_release.dylib"; }
        else #if !USE_GL && CPU == .ARM64 &&  DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_arm64_metal_debug.dylib"; }
        else #if !USE_GL && CPU == .ARM64 && !DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_arm64_metal_release.dylib"; }
        else #if !USE_GL && CPU == .X64   &&  DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_x64_metal_debug.dylib"; }
        else #if !USE_GL && CPU == .X64   && !DEBUG { sokol_gfx_clib :: #library "../dylib/sokol_dylib_macos_x64_metal_release.dylib"; }
    } else {
        #if USE_GL {
            #system_library,link_always "Cocoa"; #system_library,link_always "QuartzCore"; #system_library,link_always "OpenGL";
            #if CPU == .ARM64 {
                #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_arm64_gl_debug";   }
                else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_arm64_gl_release"; }
            } else {
                #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_x64_gl_debug";   }
                else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_x64_gl_release"; }
            }
        } else {
            #library,link_always "../../libclang_rt.osx"; #system_library,link_always "Cocoa"; #system_library,link_always "QuartzCore"; #system_library,link_always "Metal";
            #if CPU == .ARM64 {
                #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_arm64_metal_debug";   }
                else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_arm64_metal_release"; }
            } else {
                #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_x64_metal_debug";   }
                else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_macos_x64_metal_release"; }
            }
        }
    }
} else #if OS == .LINUX {
    #system_library,link_always "libXcursor"; #system_library,link_always "libX11"; #system_library,link_always "libXi"; #system_library,link_always "libGL";
    #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_linux_x64_gl_debug";   }
    else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_linux_x64_gl_release"; }
} else #if OS == .WASM {
    #if  DEBUG { sokol_gfx_clib :: #library,no_dll "sokol_gfx_wasm_gl_debug";   }
    else       { sokol_gfx_clib :: #library,no_dll "sokol_gfx_wasm_gl_release"; }
} else {
    log_error("This OS is currently not supported");
}

// setup and misc functions
sg_setup :: (desc: *sg_desc) -> void #foreign sokol_gfx_clib;
sg_shutdown :: () -> void #foreign sokol_gfx_clib;
sg_isvalid :: () -> bool #foreign sokol_gfx_clib;
sg_reset_state_cache :: () -> void #foreign sokol_gfx_clib;
sg_install_trace_hooks :: (trace_hooks: *sg_trace_hooks) -> sg_trace_hooks #foreign sokol_gfx_clib;
sg_push_debug_group :: (name: *u8) -> void #foreign sokol_gfx_clib;
sg_pop_debug_group :: () -> void #foreign sokol_gfx_clib;
sg_add_commit_listener :: (listener: sg_commit_listener) -> bool #foreign sokol_gfx_clib;
sg_remove_commit_listener :: (listener: sg_commit_listener) -> bool #foreign sokol_gfx_clib;
// resource creation and destruction
sg_make_buffer :: (desc: *sg_buffer_desc) -> sg_buffer #foreign sokol_gfx_clib;
sg_make_image :: (desc: *sg_image_desc) -> sg_image #foreign sokol_gfx_clib;
sg_make_sampler :: (desc: *sg_sampler_desc) -> sg_sampler #foreign sokol_gfx_clib;
sg_make_shader :: (desc: *sg_shader_desc) -> sg_shader #foreign sokol_gfx_clib;
sg_make_pipeline :: (desc: *sg_pipeline_desc) -> sg_pipeline #foreign sokol_gfx_clib;
sg_make_view :: (desc: *sg_view_desc) -> sg_view #foreign sokol_gfx_clib;
sg_destroy_buffer :: (buf: sg_buffer) -> void #foreign sokol_gfx_clib;
sg_destroy_image :: (img: sg_image) -> void #foreign sokol_gfx_clib;
sg_destroy_sampler :: (smp: sg_sampler) -> void #foreign sokol_gfx_clib;
sg_destroy_shader :: (shd: sg_shader) -> void #foreign sokol_gfx_clib;
sg_destroy_pipeline :: (pip: sg_pipeline) -> void #foreign sokol_gfx_clib;
sg_destroy_view :: (view: sg_view) -> void #foreign sokol_gfx_clib;
// render and compute functions
sg_begin_pass :: (pass: *sg_pass) -> void #foreign sokol_gfx_clib;
sg_apply_viewport :: (x: s32, y: s32, width: s32, height: s32, origin_top_left: bool) -> void #foreign sokol_gfx_clib;
sg_apply_viewportf :: (x: float, y: float, width: float, height: float, origin_top_left: bool) -> void #foreign sokol_gfx_clib;
sg_apply_scissor_rect :: (x: s32, y: s32, width: s32, height: s32, origin_top_left: bool) -> void #foreign sokol_gfx_clib;
sg_apply_scissor_rectf :: (x: float, y: float, width: float, height: float, origin_top_left: bool) -> void #foreign sokol_gfx_clib;
sg_apply_pipeline :: (pip: sg_pipeline) -> void #foreign sokol_gfx_clib;
sg_apply_bindings :: (bindings: *sg_bindings) -> void #foreign sokol_gfx_clib;
sg_apply_uniforms :: (ub_slot: s32, data: *sg_range) -> void #foreign sokol_gfx_clib;
sg_apply_stencil_ref :: (sref: u8) -> void #foreign sokol_gfx_clib;
sg_apply_blend_color :: (color: sg_color) -> void #foreign sokol_gfx_clib;
sg_draw :: (base_element: s32, num_elements: s32, num_instances: s32) -> void #foreign sokol_gfx_clib;
sg_draw_ex :: (base_element: s32, num_elements: s32, num_instances: s32, base_vertex: s32, base_instance: s32) -> void #foreign sokol_gfx_clib;
sg_draw_indirect :: (buf: sg_buffer, offset: s32) -> void #foreign sokol_gfx_clib;
sg_dispatch :: (num_groups_x: s32, num_groups_y: s32, num_groups_z: s32) -> void #foreign sokol_gfx_clib;
sg_dispatch_indirect :: (buf: sg_buffer, offset: s32) -> void #foreign sokol_gfx_clib;
sg_end_pass :: () -> void #foreign sokol_gfx_clib;
sg_commit :: () -> void #foreign sokol_gfx_clib;
// resource update functions (wip new resource update api)
sg_write_buffer_transient :: (desc: *sg_write_buffer_desc) -> void #foreign sokol_gfx_clib;
sg_write_image_transient :: (desc: *sg_write_image_desc) -> void #foreign sokol_gfx_clib;
sg_write_buffer_unsealed :: (desc: *sg_write_buffer_desc) -> void #foreign sokol_gfx_clib;
sg_write_image_unsealed :: (desc: *sg_write_image_desc) -> void #foreign sokol_gfx_clib;
sg_seal_buffer :: (buf: sg_buffer) -> void #foreign sokol_gfx_clib;
sg_seal_image :: (img: sg_image) -> void #foreign sokol_gfx_clib;
sg_copy_buffer_to_buffer :: (desc: *sg_copy_buffer_to_buffer_desc) -> void #foreign sokol_gfx_clib;
sg_copy_buffer_to_image :: (desc: *sg_copy_buffer_to_image_desc) -> void #foreign sokol_gfx_clib;
sg_copy_image_to_image :: (desc: *sg_copy_image_to_image_desc) -> void #foreign sokol_gfx_clib;
// getting information
sg_query_desc :: () -> sg_desc #foreign sokol_gfx_clib;
sg_query_backend :: () -> sg_backend #foreign sokol_gfx_clib;
sg_query_features :: () -> sg_features #foreign sokol_gfx_clib;
sg_query_limits :: () -> sg_limits #foreign sokol_gfx_clib;
sg_query_pixelformat :: (fmt: sg_pixel_format) -> sg_pixelformat_info #foreign sokol_gfx_clib;
sg_query_row_pitch :: (fmt: sg_pixel_format, width: s32, row_align_bytes: s32) -> s32 #foreign sokol_gfx_clib;
sg_query_surface_pitch :: (fmt: sg_pixel_format, width: s32, height: s32, row_align_bytes: s32) -> s32 #foreign sokol_gfx_clib;
sg_query_pass_state :: () -> sg_pass_state #foreign sokol_gfx_clib;
// get current state of a resource (INITIAL, ALLOC, VALID, FAILED, INVALID)
sg_query_buffer_state :: (buf: sg_buffer) -> sg_resource_state #foreign sokol_gfx_clib;
sg_query_image_state :: (img: sg_image) -> sg_resource_state #foreign sokol_gfx_clib;
sg_query_sampler_state :: (smp: sg_sampler) -> sg_resource_state #foreign sokol_gfx_clib;
sg_query_shader_state :: (shd: sg_shader) -> sg_resource_state #foreign sokol_gfx_clib;
sg_query_pipeline_state :: (pip: sg_pipeline) -> sg_resource_state #foreign sokol_gfx_clib;
sg_query_view_state :: (view: sg_view) -> sg_resource_state #foreign sokol_gfx_clib;
// get runtime information about a resource
sg_query_buffer_info :: (buf: sg_buffer) -> sg_buffer_info #foreign sokol_gfx_clib;
sg_query_image_info :: (img: sg_image) -> sg_image_info #foreign sokol_gfx_clib;
sg_query_sampler_info :: (smp: sg_sampler) -> sg_sampler_info #foreign sokol_gfx_clib;
sg_query_shader_info :: (shd: sg_shader) -> sg_shader_info #foreign sokol_gfx_clib;
sg_query_pipeline_info :: (pip: sg_pipeline) -> sg_pipeline_info #foreign sokol_gfx_clib;
sg_query_view_info :: (view: sg_view) -> sg_view_info #foreign sokol_gfx_clib;
// get desc structs matching a specific resource (NOTE that not all creation attributes may be provided)
sg_query_buffer_desc :: (buf: sg_buffer) -> sg_buffer_desc #foreign sokol_gfx_clib;
sg_query_image_desc :: (img: sg_image) -> sg_image_desc #foreign sokol_gfx_clib;
sg_query_sampler_desc :: (smp: sg_sampler) -> sg_sampler_desc #foreign sokol_gfx_clib;
sg_query_shader_desc :: (shd: sg_shader) -> sg_shader_desc #foreign sokol_gfx_clib;
sg_query_pipeline_desc :: (pip: sg_pipeline) -> sg_pipeline_desc #foreign sokol_gfx_clib;
sg_query_view_desc :: (view: sg_view) -> sg_view_desc #foreign sokol_gfx_clib;
// get resource creation desc struct with their default values replaced
sg_query_buffer_defaults :: (desc: *sg_buffer_desc) -> sg_buffer_desc #foreign sokol_gfx_clib;
sg_query_image_defaults :: (desc: *sg_image_desc) -> sg_image_desc #foreign sokol_gfx_clib;
sg_query_sampler_defaults :: (desc: *sg_sampler_desc) -> sg_sampler_desc #foreign sokol_gfx_clib;
sg_query_shader_defaults :: (desc: *sg_shader_desc) -> sg_shader_desc #foreign sokol_gfx_clib;
sg_query_pipeline_defaults :: (desc: *sg_pipeline_desc) -> sg_pipeline_desc #foreign sokol_gfx_clib;
sg_query_view_defaults :: (desc: *sg_view_desc) -> sg_view_desc #foreign sokol_gfx_clib;
// assorted query functions
sg_query_buffer_size :: (buf: sg_buffer) -> u64 #foreign sokol_gfx_clib;
sg_query_buffer_usage :: (buf: sg_buffer) -> sg_buffer_usage #foreign sokol_gfx_clib;
sg_query_image_type :: (img: sg_image) -> sg_image_type #foreign sokol_gfx_clib;
sg_query_image_width :: (img: sg_image) -> s32 #foreign sokol_gfx_clib;
sg_query_image_height :: (img: sg_image) -> s32 #foreign sokol_gfx_clib;
sg_query_image_num_slices :: (img: sg_image) -> s32 #foreign sokol_gfx_clib;
sg_query_image_num_mipmaps :: (img: sg_image) -> s32 #foreign sokol_gfx_clib;
sg_query_image_pixelformat :: (img: sg_image) -> sg_pixel_format #foreign sokol_gfx_clib;
sg_query_image_usage :: (img: sg_image) -> sg_image_usage #foreign sokol_gfx_clib;
sg_query_image_sample_count :: (img: sg_image) -> s32 #foreign sokol_gfx_clib;
sg_query_view_type :: (view: sg_view) -> sg_view_type #foreign sokol_gfx_clib;
sg_query_view_image :: (view: sg_view) -> sg_image #foreign sokol_gfx_clib;
sg_query_view_buffer :: (view: sg_view) -> sg_buffer #foreign sokol_gfx_clib;
// separate resource allocation and initialization (for async setup)
sg_alloc_buffer :: () -> sg_buffer #foreign sokol_gfx_clib;
sg_alloc_image :: () -> sg_image #foreign sokol_gfx_clib;
sg_alloc_sampler :: () -> sg_sampler #foreign sokol_gfx_clib;
sg_alloc_shader :: () -> sg_shader #foreign sokol_gfx_clib;
sg_alloc_pipeline :: () -> sg_pipeline #foreign sokol_gfx_clib;
sg_alloc_view :: () -> sg_view #foreign sokol_gfx_clib;
sg_dealloc_buffer :: (buf: sg_buffer) -> void #foreign sokol_gfx_clib;
sg_dealloc_image :: (img: sg_image) -> void #foreign sokol_gfx_clib;
sg_dealloc_sampler :: (smp: sg_sampler) -> void #foreign sokol_gfx_clib;
sg_dealloc_shader :: (shd: sg_shader) -> void #foreign sokol_gfx_clib;
sg_dealloc_pipeline :: (pip: sg_pipeline) -> void #foreign sokol_gfx_clib;
sg_dealloc_view :: (view: sg_view) -> void #foreign sokol_gfx_clib;
sg_init_buffer :: (buf: sg_buffer, desc: *sg_buffer_desc) -> void #foreign sokol_gfx_clib;
sg_init_image :: (img: sg_image, desc: *sg_image_desc) -> void #foreign sokol_gfx_clib;
sg_init_sampler :: (smg: sg_sampler, desc: *sg_sampler_desc) -> void #foreign sokol_gfx_clib;
sg_init_shader :: (shd: sg_shader, desc: *sg_shader_desc) -> void #foreign sokol_gfx_clib;
sg_init_pipeline :: (pip: sg_pipeline, desc: *sg_pipeline_desc) -> void #foreign sokol_gfx_clib;
sg_init_view :: (view: sg_view, desc: *sg_view_desc) -> void #foreign sokol_gfx_clib;
sg_uninit_buffer :: (buf: sg_buffer) -> void #foreign sokol_gfx_clib;
sg_uninit_image :: (img: sg_image) -> void #foreign sokol_gfx_clib;
sg_uninit_sampler :: (smp: sg_sampler) -> void #foreign sokol_gfx_clib;
sg_uninit_shader :: (shd: sg_shader) -> void #foreign sokol_gfx_clib;
sg_uninit_pipeline :: (pip: sg_pipeline) -> void #foreign sokol_gfx_clib;
sg_uninit_view :: (view: sg_view) -> void #foreign sokol_gfx_clib;
sg_fail_buffer :: (buf: sg_buffer) -> void #foreign sokol_gfx_clib;
sg_fail_image :: (img: sg_image) -> void #foreign sokol_gfx_clib;
sg_fail_sampler :: (smp: sg_sampler) -> void #foreign sokol_gfx_clib;
sg_fail_shader :: (shd: sg_shader) -> void #foreign sokol_gfx_clib;
sg_fail_pipeline :: (pip: sg_pipeline) -> void #foreign sokol_gfx_clib;
sg_fail_view :: (view: sg_view) -> void #foreign sokol_gfx_clib;
// frame and total stats
sg_enable_stats :: () -> void #foreign sokol_gfx_clib;
sg_disable_stats :: () -> void #foreign sokol_gfx_clib;
sg_stats_enabled :: () -> bool #foreign sokol_gfx_clib;
sg_query_stats :: () -> sg_stats #foreign sokol_gfx_clib;
// D3D11: return ID3D11Device
sg_d3d11_device :: () -> *void #foreign sokol_gfx_clib;
// D3D11: return ID3D11DeviceContext
sg_d3d11_device_context :: () -> *void #foreign sokol_gfx_clib;
// D3D11: get internal buffer resource objects
sg_d3d11_query_buffer_info :: (buf: sg_buffer) -> sg_d3d11_buffer_info #foreign sokol_gfx_clib;
// D3D11: get internal image resource objects
sg_d3d11_query_image_info :: (img: sg_image) -> sg_d3d11_image_info #foreign sokol_gfx_clib;
// D3D11: get internal sampler resource objects
sg_d3d11_query_sampler_info :: (smp: sg_sampler) -> sg_d3d11_sampler_info #foreign sokol_gfx_clib;
// D3D11: get internal shader resource objects
sg_d3d11_query_shader_info :: (shd: sg_shader) -> sg_d3d11_shader_info #foreign sokol_gfx_clib;
// D3D11: get internal pipeline resource objects
sg_d3d11_query_pipeline_info :: (pip: sg_pipeline) -> sg_d3d11_pipeline_info #foreign sokol_gfx_clib;
// D3D11: get internal view resource objects
sg_d3d11_query_view_info :: (view: sg_view) -> sg_d3d11_view_info #foreign sokol_gfx_clib;
// Metal: return __bridge-casted MTLDevice
sg_mtl_device :: () -> *void #foreign sokol_gfx_clib;
// Metal: return __bridge-casted MTLRenderCommandEncoder when inside render pass (otherwise zero)
sg_mtl_render_command_encoder :: () -> *void #foreign sokol_gfx_clib;
// Metal: return __bridge-casted MTLComputeCommandEncoder when inside compute pass (otherwise zero)
sg_mtl_compute_command_encoder :: () -> *void #foreign sokol_gfx_clib;
// Metal: return __bridge-casted MTLCommandQueue
sg_mtl_command_queue :: () -> *void #foreign sokol_gfx_clib;
// Metal: get internal __bridge-casted buffer resource objects
sg_mtl_query_buffer_info :: (buf: sg_buffer) -> sg_mtl_buffer_info #foreign sokol_gfx_clib;
// Metal: get internal __bridge-casted image resource objects
sg_mtl_query_image_info :: (img: sg_image) -> sg_mtl_image_info #foreign sokol_gfx_clib;
// Metal: get internal __bridge-casted sampler resource objects
sg_mtl_query_sampler_info :: (smp: sg_sampler) -> sg_mtl_sampler_info #foreign sokol_gfx_clib;
// Metal: get internal __bridge-casted shader resource objects
sg_mtl_query_shader_info :: (shd: sg_shader) -> sg_mtl_shader_info #foreign sokol_gfx_clib;
// Metal: get internal __bridge-casted pipeline resource objects
sg_mtl_query_pipeline_info :: (pip: sg_pipeline) -> sg_mtl_pipeline_info #foreign sokol_gfx_clib;
// WebGPU: return WGPUDevice object
sg_wgpu_device :: () -> *void #foreign sokol_gfx_clib;
// WebGPU: return WGPUQueue object
sg_wgpu_queue :: () -> *void #foreign sokol_gfx_clib;
// WebGPU: return this frame's WGPUCommandEncoder
sg_wgpu_command_encoder :: () -> *void #foreign sokol_gfx_clib;
// WebGPU: return WGPURenderPassEncoder of current pass (returns 0 when outside pass or in a compute pass)
sg_wgpu_render_pass_encoder :: () -> *void #foreign sokol_gfx_clib;
// WebGPU: return WGPUComputePassEncoder of current pass (returns 0 when outside pass or in a render pass)
sg_wgpu_compute_pass_encoder :: () -> *void #foreign sokol_gfx_clib;
// WebGPU: get internal buffer resource objects
sg_wgpu_query_buffer_info :: (buf: sg_buffer) -> sg_wgpu_buffer_info #foreign sokol_gfx_clib;
// WebGPU: get internal image resource objects
sg_wgpu_query_image_info :: (img: sg_image) -> sg_wgpu_image_info #foreign sokol_gfx_clib;
// WebGPU: get internal sampler resource objects
sg_wgpu_query_sampler_info :: (smp: sg_sampler) -> sg_wgpu_sampler_info #foreign sokol_gfx_clib;
// WebGPU: get internal shader resource objects
sg_wgpu_query_shader_info :: (shd: sg_shader) -> sg_wgpu_shader_info #foreign sokol_gfx_clib;
// WebGPU: get internal pipeline resource objects
sg_wgpu_query_pipeline_info :: (pip: sg_pipeline) -> sg_wgpu_pipeline_info #foreign sokol_gfx_clib;
// WebGPU: get internal view resource objects
sg_wgpu_query_view_info :: (view: sg_view) -> sg_wgpu_view_info #foreign sokol_gfx_clib;
// GL: get internal buffer resource objects
sg_gl_query_buffer_info :: (buf: sg_buffer) -> sg_gl_buffer_info #foreign sokol_gfx_clib;
// GL: get internal image resource objects
sg_gl_query_image_info :: (img: sg_image) -> sg_gl_image_info #foreign sokol_gfx_clib;
// GL: get internal sampler resource objects
sg_gl_query_sampler_info :: (smp: sg_sampler) -> sg_gl_sampler_info #foreign sokol_gfx_clib;
// GL: get internal shader resource objects
sg_gl_query_shader_info :: (shd: sg_shader) -> sg_gl_shader_info #foreign sokol_gfx_clib;
// GL: get internal view resource objects
sg_gl_query_view_info :: (view: sg_view) -> sg_gl_view_info #foreign sokol_gfx_clib;

sg_buffer :: struct {
    id : u32;
}

sg_image :: struct {
    id : u32;
}

sg_sampler :: struct {
    id : u32;
}

sg_shader :: struct {
    id : u32;
}

sg_pipeline :: struct {
    id : u32;
}

sg_view :: struct {
    id : u32;
}

sg_range :: struct {
    ptr : *void;
    size : u64;
}

INVALID_ID :: 0;
NUM_INFLIGHT_FRAMES :: 2;
MAX_COLOR_ATTACHMENTS :: 8;
MAX_UNIFORMBLOCK_MEMBERS :: 16;
MAX_VERTEX_ATTRIBUTES :: 16;
MAX_VERTEXBUFFER_BINDSLOTS :: 8;
MAX_UNIFORMBLOCK_BINDSLOTS :: 8;
MAX_VIEW_BINDSLOTS :: 32;
MAX_SAMPLER_BINDSLOTS :: 14;
MAX_TEXTURE_SAMPLER_PAIRS :: 32;
MAX_PORTABLE_COLOR_ATTACHMENTS :: 4;
MAX_PORTABLE_TEXTURE_BINDINGS_PER_STAGE :: 16;
MAX_PORTABLE_STORAGEBUFFER_BINDINGS_PER_STAGE :: 8;
MAX_PORTABLE_STORAGEIMAGE_BINDINGS_PER_STAGE :: 4;

sg_color :: struct {
    r : float;
    g : float;
    b : float;
    a : float;
}

/*
    sg_backend

    The active 3D-API backend, use the function sg_query_backend()
    to get the currently active backend.
*/
sg_backend :: enum u32 {
    GLCORE;
    GLES3;
    D3D11;
    METAL_IOS;
    METAL_MACOS;
    METAL_SIMULATOR;
    WGPU;
    VULKAN;
    DUMMY;
}

/*
    sg_pixel_format

    sokol_gfx.h basically uses the same pixel formats as WebGPU, since these
    are supported on most newer GPUs.

    A pixelformat name consist of three parts:

        - components (R, RG, RGB or RGBA)
        - bit width per component (8, 16 or 32)
        - component data type:
            - unsigned normalized (no postfix)
            - signed normalized (SN postfix)
            - unsigned integer (UI postfix)
            - signed integer (SI postfix)
            - float (F postfix)

    Not all pixel formats can be used for everything, call sg_query_pixelformat()
    to inspect the capabilities of a given pixelformat. The function returns
    an sg_pixelformat_info struct with the following members:

        - sample: the pixelformat can be sampled as texture at least with
                  nearest filtering
        - filter: the pixelformat can be sampled as texture with linear
                  filtering
        - render: the pixelformat can be used as render-pass attachment
        - blend:  blending is supported when used as render-pass attachment
        - msaa:   multisample-antialiasing is supported when used
                  as render-pass attachment
        - depth:  the pixelformat can be used for depth-stencil attachments
        - compressed: this is a block-compressed format
        - bytes_per_pixel: the numbers of bytes in a pixel (0 for compressed formats)

    The default pixel format for texture images is SG_PIXELFORMAT_RGBA8.

    The default pixel format for pass attachment images is platform-dependent
    and taken from the sg_environment struct passed into sg_setup(). Typically
    the default formats are:

        - for the Metal, D3D11 and WebGPU backends: SG_PIXELFORMAT_BGRA8
        - for GL backends: SG_PIXELFORMAT_RGBA8
*/
sg_pixel_format :: enum u32 {
    DEFAULT;
    NONE;
    R8;
    R8SN;
    R8UI;
    R8SI;
    R16;
    R16SN;
    R16UI;
    R16SI;
    R16F;
    RG8;
    RG8SN;
    RG8UI;
    RG8SI;
    R32UI;
    R32SI;
    R32F;
    RG16;
    RG16SN;
    RG16UI;
    RG16SI;
    RG16F;
    RGBA8;
    SRGB8A8;
    RGBA8SN;
    RGBA8UI;
    RGBA8SI;
    BGRA8;
    SBGR8A8;
    RGB10A2;
    RG11B10F;
    RGB9E5;
    RG32UI;
    RG32SI;
    RG32F;
    RGBA16;
    RGBA16SN;
    RGBA16UI;
    RGBA16SI;
    RGBA16F;
    RGBA32UI;
    RGBA32SI;
    RGBA32F;
    DEPTH;
    DEPTH_STENCIL;
    DEPTH16;
    DEPTH32F;
    BC1_RGBA;
    BC2_RGBA;
    BC3_RGBA;
    BC3_SRGBA;
    BC4_R;
    BC4_RSN;
    BC5_RG;
    BC5_RGSN;
    BC6H_RGBF;
    BC6H_RGBUF;
    BC7_RGBA;
    BC7_SRGBA;
    ETC2_RGB8;
    ETC2_SRGB8;
    ETC2_RGB8A1;
    ETC2_RGBA8;
    ETC2_SRGB8A8;
    EAC_R11;
    EAC_R11SN;
    EAC_RG11;
    EAC_RG11SN;
    ASTC_4x4_RGBA;
    ASTC_4x4_SRGBA;
}

sg_pixelformat_info :: struct {
    sample : bool;
    filter : bool;
    render : bool;
    blend : bool;
    msaa : bool;
    depth : bool;
    compressed : bool;
    read : bool;
    write : bool;
    bytes_per_pixel : s32;
}

sg_features :: struct {
    origin_top_left : bool;
    image_clamp_to_border : bool;
    mrt_independent_blend_state : bool;
    mrt_independent_write_mask : bool;
    compute : bool;
    msaa_texture_bindings : bool;
    separate_buffer_types : bool;
    draw_base_vertex : bool;
    draw_base_instance : bool;
    draw_indirect_base_instance : bool;
    draw_indirect_index_buffer_offset : bool;
    dual_source_blending : bool;
    vertexformat_int10_n2 : bool;
    copy_buffer_to_image_relaxed_buffer_type : bool;
    copy_buffer_to_image_relaxed_bytes_per_row : bool;
    copy_image_to_image_relaxed_pixel_format : bool;
    gl_texture_views : bool;
}

sg_limits :: struct {
    max_image_size_2d : s32;
    max_image_size_cube : s32;
    max_image_size_3d : s32;
    max_image_size_array : s32;
    max_image_array_layers : s32;
    max_vertex_attrs : s32;
    max_color_attachments : s32;
    max_texture_bindings_per_stage : s32;
    max_storage_buffer_bindings_per_stage : s32;
    max_storage_image_bindings_per_stage : s32;
    gl_max_vertex_uniform_components : s32;
    gl_max_combined_texture_image_units : s32;
    d3d11_max_unordered_access_views : s32;
    vk_min_uniform_buffer_offset_alignment : s32;
}

/*
    sg_resource_state

    The current state of a resource in its resource pool.
    Resources start in the INITIAL state, which means the
    pool slot is unoccupied and can be allocated. When a resource is
    created, first an id is allocated, and the resource pool slot
    is set to state ALLOC. After allocation, the resource is
    initialized, which may result in the VALID, UNSEALED or FAILED state.
    UNSEALED is a special state for immutable buffers and images which
    allows to write data into the resource after the creation call.
    The reason why allocation and initialization are separate is because
    some resource types (e.g. buffers and images) might be asynchronously
    initialized by the user application. If a resource which is not
    in the VALID state is attempted to be used for rendering, rendering
    operations will silently be dropped.

    The special INVALID state is returned in sg_query_xxx_state() if no
    resource object exists for the provided resource id.
*/
sg_resource_state :: enum u32 {
    INITIAL;
    ALLOC;
    UNSEALED;
    VALID;
    FAILED;
    INVALID;
}

/*
    sg_index_type

    Indicates whether indexed rendering (fetching vertex-indices from an
    index buffer) is used, and if yes, the index data type (16- or 32-bits).

    This is used in the sg_pipeline_desc.index_type member when creating a
    pipeline object.

    The default index type is SG_INDEXTYPE_NONE.
*/
sg_index_type :: enum u32 {
    DEFAULT;
    NONE;
    UINT16;
    UINT32;
}

/*
    sg_image_type

    Indicates the basic type of an image object (2D-texture, cubemap,
    3D-texture or 2D-array-texture). Used in the sg_image_desc.type member when
    creating an image, and in sg_shader_image_desc to describe a sampled texture
    in the shader (both must match and will be checked in the validation layer
    when calling sg_apply_bindings).

    The default image type when creating an image is SG_IMAGETYPE_2D.
*/
sg_image_type :: enum u32 {
    DEFAULT;
    _2D;
    CUBE;
    _3D;
    ARRAY;
}

/*
    sg_image_sample_type

    The basic data type of a texture sample as expected by a shader.
    Must be provided in sg_shader_image and used by the validation
    layer in sg_apply_bindings() to check if the provided image object
    is compatible with what the shader expects. Apart from the sokol-gfx
    validation layer, WebGPU is the only backend API which actually requires
    matching texture and sampler type to be provided upfront for validation
    (other 3D APIs treat texture/sampler type mismatches as undefined behaviour).

    NOTE that the following texture pixel formats require the use
    of SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT, combined with a sampler
    of type SG_SAMPLERTYPE_NONFILTERING:

    - SG_PIXELFORMAT_R32F
    - SG_PIXELFORMAT_RG32F
    - SG_PIXELFORMAT_RGBA32F

    (when using sokol-shdc, also check out the meta tags `@image_sample_type`
    and `@sampler_type`)
*/
sg_image_sample_type :: enum u32 {
    DEFAULT;
    FLOAT;
    DEPTH;
    SINT;
    UINT;
    UNFILTERABLE_FLOAT;
}

/*
    sg_sampler_type

    The basic type of a texture sampler (sampling vs comparison) as
    defined in a shader. Must be provided in sg_shader_sampler_desc.

    sg_image_sample_type and sg_sampler_type for a texture/sampler
    pair must be compatible with each other, specifically only
    the following pairs are allowed:

    - SG_IMAGESAMPLETYPE_FLOAT => (SG_SAMPLERTYPE_FILTERING or SG_SAMPLERTYPE_NONFILTERING)
    - SG_IMAGESAMPLETYPE_UNFILTERABLE_FLOAT => SG_SAMPLERTYPE_NONFILTERING
    - SG_IMAGESAMPLETYPE_SINT => SG_SAMPLERTYPE_NONFILTERING
    - SG_IMAGESAMPLETYPE_UINT => SG_SAMPLERTYPE_NONFILTERING
    - SG_IMAGESAMPLETYPE_DEPTH => SG_SAMPLERTYPE_COMPARISON
*/
sg_sampler_type :: enum u32 {
    DEFAULT;
    FILTERING;
    NONFILTERING;
    COMPARISON;
}

/*
    sg_primitive_type

    This is the common subset of 3D primitive types supported across all 3D
    APIs. This is used in the sg_pipeline_desc.primitive_type member when
    creating a pipeline object.

    The default primitive type is SG_PRIMITIVETYPE_TRIANGLES.
*/
sg_primitive_type :: enum u32 {
    DEFAULT;
    POINTS;
    LINES;
    LINE_STRIP;
    TRIANGLES;
    TRIANGLE_STRIP;
}

/*
    sg_filter

    The filtering mode when sampling a texture image. This is
    used in the sg_sampler_desc.min_filter, sg_sampler_desc.mag_filter
    and sg_sampler_desc.mipmap_filter members when creating a sampler object.

    For the default is SG_FILTER_NEAREST.
*/
sg_filter :: enum u32 {
    DEFAULT;
    NEAREST;
    LINEAR;
}

/*
    sg_wrap

    The texture coordinates wrapping mode when sampling a texture
    image. This is used in the sg_image_desc.wrap_u, .wrap_v
    and .wrap_w members when creating an image.

    The default wrap mode is SG_WRAP_REPEAT.

    NOTE: SG_WRAP_CLAMP_TO_BORDER is not supported on all backends
    and platforms. To check for support, call sg_query_features()
    and check the "clamp_to_border" boolean in the returned
    sg_features struct.

    Platforms which don't support SG_WRAP_CLAMP_TO_BORDER will silently fall back
    to SG_WRAP_CLAMP_TO_EDGE without a validation error.
*/
sg_wrap :: enum u32 {
    DEFAULT;
    REPEAT;
    CLAMP_TO_EDGE;
    CLAMP_TO_BORDER;
    MIRRORED_REPEAT;
}

/*
    sg_border_color

    The border color to use when sampling a texture, and the UV wrap
    mode is SG_WRAP_CLAMP_TO_BORDER.

    The default border color is SG_BORDERCOLOR_OPAQUE_BLACK
*/
sg_border_color :: enum u32 {
    DEFAULT;
    TRANSPARENT_BLACK;
    OPAQUE_BLACK;
    OPAQUE_WHITE;
}

/*
    sg_vertex_format

    The data type of a vertex component. This is used to describe
    the layout of input vertex data when creating a pipeline object.

    NOTE that specific mapping rules exist from the CPU-side vertex
    formats to the vertex attribute base type in the vertex shader code
    (see doc header section 'ON VERTEX FORMATS').
*/
sg_vertex_format :: enum u32 {
    INVALID;
    FLOAT;
    FLOAT2;
    FLOAT3;
    FLOAT4;
    INT;
    INT2;
    INT3;
    INT4;
    UINT;
    UINT2;
    UINT3;
    UINT4;
    BYTE4;
    BYTE4N;
    UBYTE4;
    UBYTE4N;
    SHORT2;
    SHORT2N;
    USHORT2;
    USHORT2N;
    SHORT4;
    SHORT4N;
    USHORT4;
    USHORT4N;
    INT10_N2;
    UINT10_N2;
    HALF2;
    HALF4;
}

/*
    sg_vertex_step

    Defines whether the input pointer of a vertex input stream is advanced
    'per vertex' or 'per instance'. The default step-func is
    SG_VERTEXSTEP_PER_VERTEX. SG_VERTEXSTEP_PER_INSTANCE is used with
    instanced-rendering.

    The vertex-step is part of the vertex-layout definition
    when creating pipeline objects.
*/
sg_vertex_step :: enum u32 {
    DEFAULT;
    PER_VERTEX;
    PER_INSTANCE;
}

/*
    sg_uniform_type

    The data type of a uniform block member. This is used to
    describe the internal layout of uniform blocks when creating
    a shader object. This is only required for the GL backend, all
    other backends will ignore the interior layout of uniform blocks.
*/
sg_uniform_type :: enum u32 {
    INVALID;
    FLOAT;
    FLOAT2;
    FLOAT3;
    FLOAT4;
    INT;
    INT2;
    INT3;
    INT4;
    MAT4;
}

/*
    sg_uniform_layout

    A hint for the interior memory layout of uniform blocks. This is
    only relevant for the GL backend where the internal layout
    of uniform blocks must be known to sokol-gfx. For all other backends the
    internal memory layout of uniform blocks doesn't matter, sokol-gfx
    will just pass uniform data as an opaque memory blob to the
    3D backend.

    SG_UNIFORMLAYOUT_NATIVE (default)
        Native layout means that a 'backend-native' memory layout
        is used. For the GL backend this means that uniforms
        are packed tightly in memory (e.g. there are no padding
        bytes).

    SG_UNIFORMLAYOUT_STD140
        The memory layout is a subset of std140. Arrays are only
        allowed for the FLOAT4, INT4 and MAT4. Alignment is as
        is as follows:

            FLOAT, INT:         4 byte alignment
            FLOAT2, INT2:       8 byte alignment
            FLOAT3, INT3:       16 byte alignment(!)
            FLOAT4, INT4:       16 byte alignment
            MAT4:               16 byte alignment
            FLOAT4[], INT4[]:   16 byte alignment

        The overall size of the uniform block must be a multiple
        of 16.

    For more information search for 'UNIFORM DATA LAYOUT' in the documentation block
    at the start of the header.
*/
sg_uniform_layout :: enum u32 {
    DEFAULT;
    NATIVE;
    STD140;
}

/*
    sg_cull_mode

    The face-culling mode, this is used in the
    sg_pipeline_desc.cull_mode member when creating a
    pipeline object.

    The default cull mode is SG_CULLMODE_NONE
*/
sg_cull_mode :: enum u32 {
    DEFAULT;
    NONE;
    FRONT;
    BACK;
}

/*
    sg_face_winding

    The vertex-winding rule that determines a front-facing primitive. This
    is used in the member sg_pipeline_desc.face_winding
    when creating a pipeline object.

    The default winding is SG_FACEWINDING_CW (clockwise)
*/
sg_face_winding :: enum u32 {
    DEFAULT;
    CCW;
    CW;
}

/*
    sg_compare_func

    The compare-function for configuring depth- and stencil-ref tests
    in pipeline objects, and for texture samplers which perform a comparison
    instead of regular sampling operation.

    Used in the following structs:

    sg_pipeline_desc
        .depth
            .compare
        .stencil
            .front.compare
            .back.compare

    sg_sampler_desc
        .compare

    The default compare func for depth- and stencil-tests is
    SG_COMPAREFUNC_ALWAYS.

    The default compare func for samplers is SG_COMPAREFUNC_NEVER.
*/
sg_compare_func :: enum u32 {
    DEFAULT;
    NEVER;
    LESS;
    EQUAL;
    LESS_EQUAL;
    GREATER;
    NOT_EQUAL;
    GREATER_EQUAL;
    ALWAYS;
}

/*
    sg_stencil_op

    The operation performed on a currently stored stencil-value when a
    comparison test passes or fails. This is used when creating a pipeline
    object in the following sg_pipeline_desc struct items:

    sg_pipeline_desc
        .stencil
            .front
                .fail_op
                .depth_fail_op
                .pass_op
            .back
                .fail_op
                .depth_fail_op
                .pass_op

    The default value is SG_STENCILOP_KEEP.
*/
sg_stencil_op :: enum u32 {
    DEFAULT;
    KEEP;
    ZERO;
    REPLACE;
    INCR_CLAMP;
    DECR_CLAMP;
    INVERT;
    INCR_WRAP;
    DECR_WRAP;
}

/*
    sg_blend_factor

    The source and destination factors in blending operations.
    This is used in the following members when creating a pipeline object:

    sg_pipeline_desc
        .colors[i]
            .blend
                .src_factor_rgb
                .dst_factor_rgb
                .src_factor_alpha
                .dst_factor_alpha

    The default value is SG_BLENDFACTOR_ONE for source
    factors, and for the destination SG_BLENDFACTOR_ZERO if the associated
    blend-op is ADD, SUBTRACT or REVERSE_SUBTRACT or SG_BLENDFACTOR_ONE
    if the associated blend-op is MIN or MAX.
*/
sg_blend_factor :: enum u32 {
    DEFAULT;
    ZERO;
    ONE;
    SRC_COLOR;
    ONE_MINUS_SRC_COLOR;
    SRC_ALPHA;
    ONE_MINUS_SRC_ALPHA;
    DST_COLOR;
    ONE_MINUS_DST_COLOR;
    DST_ALPHA;
    ONE_MINUS_DST_ALPHA;
    SRC_ALPHA_SATURATED;
    BLEND_COLOR;
    ONE_MINUS_BLEND_COLOR;
    BLEND_ALPHA;
    ONE_MINUS_BLEND_ALPHA;
    SRC1_COLOR;
    ONE_MINUS_SRC1_COLOR;
    SRC1_ALPHA;
    ONE_MINUS_SRC1_ALPHA;
}

/*
    sg_blend_op

    Describes how the source and destination values are combined in the
    fragment blending operation. It is used in the following struct items
    when creating a pipeline object:

    sg_pipeline_desc
        .colors[i]
            .blend
                .op_rgb
                .op_alpha

    The default value is SG_BLENDOP_ADD.
*/
sg_blend_op :: enum u32 {
    DEFAULT;
    ADD;
    SUBTRACT;
    REVERSE_SUBTRACT;
    MIN;
    MAX;
}

/*
    sg_color_mask

    Selects the active color channels when writing a fragment color to the
    framebuffer. This is used in the members
    sg_pipeline_desc.colors[i].write_mask when creating a pipeline object.

    The default colormask is SG_COLORMASK_RGBA (write all colors channels)

    NOTE: since the color mask value 0 is reserved for the default value
    (SG_COLORMASK_RGBA), use SG_COLORMASK_NONE if all color channels
    should be disabled.
*/
sg_color_mask :: enum u32 {
    DEFAULT :: 0;
    NONE :: 16;
    R :: 1;
    G :: 2;
    RG :: 3;
    B :: 4;
    RB :: 5;
    GB :: 6;
    RGB :: 7;
    A :: 8;
    RA :: 9;
    GA :: 10;
    RGA :: 11;
    BA :: 12;
    RBA :: 13;
    GBA :: 14;
    RGBA :: 15;
}

/*
    sg_load_action

    Defines the load action that should be performed at the start of a render pass:

    SG_LOADACTION_CLEAR:        clear the render target
    SG_LOADACTION_LOAD:         load the previous content of the render target
    SG_LOADACTION_DONTCARE:     leave the render target in an undefined state

    This is used in the sg_pass_action structure.

    The default load action for all pass attachments is SG_LOADACTION_CLEAR,
    with the values rgba = { 0.0f, 0.0f, 0.0f, 1.0f }, depth=1.0f and stencil=0.

    If you want to override the default behaviour, it is important to not
    only set the clear color, but the 'action' field as well (as long as this
    is _SG_LOADACTION_DEFAULT, the value fields will be ignored).
*/
sg_load_action :: enum u32 {
    DEFAULT;
    CLEAR;
    LOAD;
    DONTCARE;
}

/*
    sg_store_action

    Defines the store action that should be performed at the end of a render pass:

    SG_STOREACTION_STORE:       store the rendered content to the color attachment image
    SG_STOREACTION_DONTCARE:    allows the GPU to discard the rendered content
*/
sg_store_action :: enum u32 {
    DEFAULT;
    STORE;
    DONTCARE;
}

sg_color_attachment_action :: struct {
    load_action : sg_load_action;
    store_action : sg_store_action;
    clear_value : sg_color;
}

sg_depth_attachment_action :: struct {
    load_action : sg_load_action;
    store_action : sg_store_action;
    clear_value : float;
}

sg_stencil_attachment_action :: struct {
    load_action : sg_load_action;
    store_action : sg_store_action;
    clear_value : u8;
}

sg_pass_action :: struct {
    colors : [8]sg_color_attachment_action;
    depth : sg_depth_attachment_action;
    stencil : sg_stencil_attachment_action;
}

sg_metal_swapchain :: struct {
    current_drawable : *void;
    depth_stencil_texture : *void;
    msaa_color_texture : *void;
}

sg_d3d11_swapchain :: struct {
    render_view : *void;
    resolve_view : *void;
    depth_stencil_view : *void;
}

sg_wgpu_swapchain :: struct {
    render_view : *void;
    resolve_view : *void;
    depth_stencil_view : *void;
}

sg_vulkan_swapchain :: struct {
    render_image : *void;
    render_view : *void;
    resolve_image : *void;
    resolve_view : *void;
    depth_stencil_image : *void;
    depth_stencil_view : *void;
    render_finished_semaphore : *void;
    present_complete_semaphore : *void;
}

sg_gl_swapchain :: struct {
    framebuffer : u32;
}

sg_swapchain :: struct {
    invalid : bool;
    width : s32;
    height : s32;
    sample_count : s32;
    color_format : sg_pixel_format;
    depth_format : sg_pixel_format;
    metal : sg_metal_swapchain;
    d3d11 : sg_d3d11_swapchain;
    wgpu : sg_wgpu_swapchain;
    vulkan : sg_vulkan_swapchain;
    gl : sg_gl_swapchain;
}

sg_attachments :: struct {
    colors : [8]sg_view;
    resolves : [8]sg_view;
    depth_stencil : sg_view;
}

sg_pass :: struct {
    _ : u32;
    compute : bool;
    action : sg_pass_action;
    attachments : sg_attachments;
    swapchain : sg_swapchain;
    label : *u8;
    _ : u32;
}

/*
    sg_pass_state

    Result of sg_query_pass_state().
*/
sg_pass_state :: enum u32 {
    NONE;
    RENDER;
    COMPUTE;
}

sg_bindings :: struct {
    vertex_buffers : [8]sg_buffer;
    vertex_buffer_offsets : [8]s32;
    index_buffer : sg_buffer;
    index_buffer_offset : s32;
    views : [32]sg_view;
    samplers : [14]sg_sampler;
}

sg_buffer_usage :: struct {
    vertex_buffer : bool;
    index_buffer : bool;
    storage_buffer : bool;
    indirect_buffer : bool;
    staging_buffer : bool;
    staging_index_buffer : bool;
    write_unsealed : bool;
    write_transient : bool;
    copy_src : bool;
    copy_dst : bool;
}

sg_buffer_desc :: struct {
    _ : u32;
    size : u64;
    usage : sg_buffer_usage;
    data : sg_range;
    label : *u8;
    gl_buffer : u32;
    mtl_buffer : *void;
    d3d11_buffer : *void;
    wgpu_buffer : *void;
    _ : u32;
}

sg_image_usage :: struct {
    storage_image : bool;
    color_attachment : bool;
    resolve_attachment : bool;
    depth_stencil_attachment : bool;
    write_unsealed : bool;
    write_transient : bool;
    copy_src : bool;
    copy_dst : bool;
}

/*
    sg_view_type

    Allows to query the type of a view object via the function sg_query_view_type()
*/
sg_view_type :: enum u32 {
    INVALID;
    STORAGEBUFFER;
    STORAGEIMAGE;
    TEXTURE;
    COLORATTACHMENT;
    RESOLVEATTACHMENT;
    DEPTHSTENCILATTACHMENT;
}

sg_image_extent :: struct {
    width : s32;
    height : s32;
    num_slices : s32;
}

sg_image_location :: struct {
    image : sg_image;
    mip_level : s32;
    x : s32;
    y : s32;
    slice : s32;
}

sg_write_image_source :: struct {
    data : sg_range;
    offset : u64;
    bytes_per_row : s32;
    bytes_per_slice : s32;
}

sg_write_image_desc :: struct {
    src : sg_write_image_source;
    dst : sg_image_location;
    size : sg_image_extent;
}

sg_buffer_location :: struct {
    buffer : sg_buffer;
    offset : u64;
}

sg_buffer_image_location :: struct {
    buffer : sg_buffer;
    offset : u64;
    bytes_per_row : s32;
    bytes_per_slice : s32;
}

sg_write_buffer_source :: struct {
    data : sg_range;
    offset : u64;
}

sg_write_buffer_desc :: struct {
    src : sg_write_buffer_source;
    dst : sg_buffer_location;
    size : u64;
}

sg_copy_buffer_to_buffer_desc :: struct {
    src : sg_buffer_location;
    dst : sg_buffer_location;
    size : u64;
}

sg_copy_buffer_to_image_desc :: struct {
    src : sg_buffer_image_location;
    dst : sg_image_location;
    size : sg_image_extent;
}

sg_copy_image_to_image_desc :: struct {
    src : sg_image_location;
    dst : sg_image_location;
    size : sg_image_extent;
}

sg_image_desc :: struct {
    _ : u32;
    type : sg_image_type;
    usage : sg_image_usage;
    width : s32;
    height : s32;
    num_slices : s32;
    num_mipmaps : s32;
    pixel_format : sg_pixel_format;
    sample_count : s32;
    data : sg_range;
    label : *u8;
    gl_texture : u32;
    gl_texture_target : u32;
    mtl_texture : *void;
    d3d11_texture : *void;
    wgpu_texture : *void;
    _ : u32;
}

sg_sampler_desc :: struct {
    _ : u32;
    min_filter : sg_filter;
    mag_filter : sg_filter;
    mipmap_filter : sg_filter;
    wrap_u : sg_wrap;
    wrap_v : sg_wrap;
    wrap_w : sg_wrap;
    min_lod : float;
    max_lod : float;
    border_color : sg_border_color;
    compare : sg_compare_func;
    max_anisotropy : u32;
    label : *u8;
    gl_sampler : u32;
    mtl_sampler : *void;
    d3d11_sampler : *void;
    wgpu_sampler : *void;
    _ : u32;
}

/*
    sg_shader_desc

    Used as parameter of sg_make_shader() to create a shader object which
    communicates shader source or bytecode and shader interface
    reflection information to sokol-gfx.

    If you use sokol-shdc you can ignore the following information since
    the sg_shader_desc struct will be code-generated.

    Otherwise you need to provide the following information to the
    sg_make_shader() call:

    - a vertex- and fragment-shader function:
        - the shader source or bytecode
        - an optional entry point name
        - for D3D11: an optional compile target when source code is provided
          (the defaults are "vs_4_0" and "ps_4_0")

    - ...or alternatively, a compute function:
        - the shader source or bytecode
        - an optional entry point name
        - for D3D11: an optional compile target when source code is provided
          (the default is "cs_5_0")

    - vertex attributes required by some backends (not for compute shaders):
        - the vertex attribute base type (undefined, float, signed int, unsigned int),
          this information is only used in the validation layer to check that the
          pipeline object vertex formats are compatible with the input vertex attribute
          type used in the vertex shader. NOTE that the default base type
          'undefined' skips the validation layer check.
        - for the GL backend: optional vertex attribute names used for name lookup
        - for the D3D11 backend: semantic names and indices

    - only for compute shaders on the Metal backend:
        - the workgroup size aka 'threads per thread-group'

          In other 3D APIs this is declared in the shader code:
            - GLSL: `layout(local_size_x=x, local_size_y=y, local_size_y=z) in;`
            - HLSL: `[numthreads(x, y, z)]`
            - WGSL: `@workgroup_size(x, y, z)`
          ...but in Metal the workgroup size is declared on the CPU side

    - reflection information for each uniform block binding used by the shader:
        - the shader stage the uniform block appears in (SG_SHADERSTAGE_*)
        - the size in bytes of the uniform block
        - backend-specific bindslots:
            - HLSL: the constant buffer register `register(b0..7)`
            - MSL: the buffer attribute `[[buffer(0..7)]]`
            - WGSL: the binding in `@group(0) @binding(0..15)`
        - GLSL only: a description of the uniform block interior
            - the memory layout standard (SG_UNIFORMLAYOUT_*)
            - for each member in the uniform block:
                - the member type (SG_UNIFORM_*)
                - if the member is an array, the array count
                - the member name

    - reflection information for each texture-, storage-buffer and
      storage-image bindings by the shader, each with an associated
      view type:
        - texture bindings => texture views
        - storage-buffer bindings => storage-buffer views
        - storage-image bindings => storage-image views

    - texture bindings must provide the following information:
        - the shader stage the texture binding appears in (SG_SHADERSTAGE_*)
        - the image type (SG_IMAGETYPE_*)
        - the image-sample type (SG_IMAGESAMPLETYPE_*)
        - whether the texture is multisampled
        - backend specific bindslots:
            - HLSL: the texture register `register(t0..31)`
            - MSL: the texture attribute `[[texture(0..31)]]`
            - WGSL: the binding in `@group(1) @binding(0..127)`

    - storage-buffer bindings must provide the following information:
        - the shader stage the storage buffer appears in (SG_SHADERSTAGE_*)
        - whether the storage buffer is readonly (must be true in vertex shaders)
        - backend specific bindslots:
            - HLSL:
                - for readonly storage buffer bindings: `register(t0..31)`
                - for read/write storage buffer bindings: `register(u0..31)`
                  in compute shaders, and `register(uN..31)` in fragment shaders
                  where N must be >= the number of color attachments used
                  in the fragment shader
            - MSL: the buffer attribute `[[buffer(8..23)]]`
            - WGSL: the binding in `@group(1) @binding(0..127)`
            - GL: the binding in `layout(binding=0..sg_limits.max_storage_buffer_bindings_per_stage)`

    - storage-image bindings must provide the following information:
        - the shader stage (*must* be SG_SHADERSTAGE_COMPUTE)
        - whether the storage image is writeonly or readwrite (for readonly
          access use a regular texture binding instead)
        - the image type expected by the shader (SG_IMAGETYPE_*)
        - the access pixel format expected by the shader (SG_PIXELFORMAT_*),
          note that only a subset of pixel formats is allowed for storage image
          bindings
        - backend specific bindslots:
            - HLSL: the UAV register `register(u0..31)`
            - MSL: the texture attribute `[[texture(0..31)]]`
            - WGSL: the binding in `@group(1) @binding(0..127)`
            - GLSL: the binding in `layout(binding=0..sg_imits.max_storage_buffer_bindings_per_stage, [access_format])`

    - reflection information for each sampler used by the shader:
        - the shader stage the sampler appears in (SG_SHADERSTAGE_*)
        - the sampler type (SG_SAMPLERTYPE_*)
        - backend specific bindslots:
            - HLSL: the sampler register `register(s0..13)`
            - MSL: the sampler attribute `[[sampler(0..13)]]`
            - WGSL: the binding in `@group(1) @binding(0..127)`

    - reflection information for each texture-sampler pair used by
      the shader:
        - the shader stage (SG_SHADERSTAGE_*)
        - the texture's array index in the sg_shader_desc.views[] array
        - the sampler's array index in the sg_shader_desc.samplers[] array
        - GLSL only: the name of the combined image-sampler object

      On non-GL backends, textures read without a sampler do not need a
      texture-sampler pair. GL requires a pair for every texture binding.

    The number and order of items in the sg_shader_desc.attrs[]
    array corresponds to the items in sg_pipeline_desc.layout.attrs.

        - sg_shader_desc.attrs[N] => sg_pipeline_desc.layout.attrs[N]

    NOTE that vertex attribute indices currently cannot have gaps.

    The items index in the sg_shader_desc.uniform_blocks[] array corresponds
    to the ub_slot arg in sg_apply_uniforms():

        - sg_shader_desc.uniform_blocks[N] => sg_apply_uniforms(N, ...)

    The items in the sg_shader_desc.views[] array directly map to
    the views in the sg_bindings.views[] array!

    For all GL backends, shader source-code must be provided. For D3D11 and Metal,
    either shader source-code or byte-code can be provided.

    NOTE that the uniform-block, view and sampler arrays may have gaps. This
    allows to use the same sg_bindings struct for different but related
    shader variations.

    For D3D11, if source code is provided, the d3dcompiler_47.dll will be loaded
    on demand. If this fails, shader creation will fail. When compiling HLSL
    source code, you can provide an optional target string via
    sg_shader_stage_desc.d3d11_target, the default target is "vs_4_0" for the
    vertex shader stage and "ps_4_0" for the pixel shader stage.
    You may optionally provide the file path to enable the default #include handler
    behavior when compiling source code.
*/
sg_shader_stage :: enum u32 {
    NONE;
    VERTEX;
    FRAGMENT;
    COMPUTE;
}

sg_shader_function :: struct {
    source : *u8;
    bytecode : sg_range;
    entry : *u8;
    d3d11_target : *u8;
    d3d11_filepath : *u8;
}

sg_shader_attr_base_type :: enum u32 {
    UNDEFINED;
    FLOAT;
    SINT;
    UINT;
}

sg_shader_vertex_attr :: struct {
    base_type : sg_shader_attr_base_type;
    glsl_name : *u8;
    hlsl_sem_name : *u8;
    hlsl_sem_index : u8;
}

sg_glsl_shader_uniform :: struct {
    type : sg_uniform_type;
    array_count : u16;
    glsl_name : *u8;
}

sg_shader_uniform_block :: struct {
    stage : sg_shader_stage;
    size : u32;
    hlsl_register_b_n : u8;
    msl_buffer_n : u8;
    wgsl_group0_binding_n : u8;
    spirv_set0_binding_n : u8;
    layout : sg_uniform_layout;
    glsl_uniforms : [16]sg_glsl_shader_uniform;
}

sg_shader_texture_view :: struct {
    stage : sg_shader_stage;
    image_type : sg_image_type;
    sample_type : sg_image_sample_type;
    multisampled : bool;
    hlsl_register_t_n : u8;
    msl_texture_n : u8;
    wgsl_group1_binding_n : u8;
    spirv_set1_binding_n : u8;
}

sg_shader_storage_buffer_view :: struct {
    stage : sg_shader_stage;
    readonly : bool;
    hlsl_register_t_n : u8;
    hlsl_register_u_n : u8;
    msl_buffer_n : u8;
    wgsl_group1_binding_n : u8;
    spirv_set1_binding_n : u8;
    glsl_binding_n : u8;
}

sg_shader_storage_image_view :: struct {
    stage : sg_shader_stage;
    image_type : sg_image_type;
    access_format : sg_pixel_format;
    writeonly : bool;
    hlsl_register_u_n : u8;
    msl_texture_n : u8;
    wgsl_group1_binding_n : u8;
    spirv_set1_binding_n : u8;
    glsl_binding_n : u8;
}

sg_shader_view :: struct {
    texture : sg_shader_texture_view;
    storage_buffer : sg_shader_storage_buffer_view;
    storage_image : sg_shader_storage_image_view;
}

sg_shader_sampler :: struct {
    stage : sg_shader_stage;
    sampler_type : sg_sampler_type;
    hlsl_register_s_n : u8;
    msl_sampler_n : u8;
    wgsl_group1_binding_n : u8;
    spirv_set1_binding_n : u8;
}

sg_shader_texture_sampler_pair :: struct {
    stage : sg_shader_stage;
    view_slot : u8;
    sampler_slot : u8;
    glsl_name : *u8;
}

sg_mtl_shader_threads_per_threadgroup :: struct {
    x : s32;
    y : s32;
    z : s32;
}

sg_shader_desc :: struct {
    _ : u32;
    vertex_func : sg_shader_function;
    fragment_func : sg_shader_function;
    compute_func : sg_shader_function;
    attrs : [16]sg_shader_vertex_attr;
    uniform_blocks : [8]sg_shader_uniform_block;
    views : [32]sg_shader_view;
    samplers : [14]sg_shader_sampler;
    texture_sampler_pairs : [32]sg_shader_texture_sampler_pair;
    mtl_threads_per_threadgroup : sg_mtl_shader_threads_per_threadgroup;
    label : *u8;
    _ : u32;
}

sg_vertex_buffer_layout_state :: struct {
    stride : s32;
    step_func : sg_vertex_step;
    step_rate : s32;
}

sg_vertex_attr_state :: struct {
    buffer_index : s32;
    offset : s32;
    format : sg_vertex_format;
}

sg_vertex_layout_state :: struct {
    buffers : [8]sg_vertex_buffer_layout_state;
    attrs : [16]sg_vertex_attr_state;
}

sg_stencil_face_state :: struct {
    compare : sg_compare_func;
    fail_op : sg_stencil_op;
    depth_fail_op : sg_stencil_op;
    pass_op : sg_stencil_op;
}

sg_stencil_state :: struct {
    enabled : bool;
    front : sg_stencil_face_state;
    back : sg_stencil_face_state;
    read_mask : u8;
    write_mask : u8;
    ref : u8;
}

sg_depth_state :: struct {
    pixel_format : sg_pixel_format;
    compare : sg_compare_func;
    write_enabled : bool;
    bias : float;
    bias_slope_scale : float;
    bias_clamp : float;
}

sg_blend_state :: struct {
    enabled : bool;
    src_factor_rgb : sg_blend_factor;
    dst_factor_rgb : sg_blend_factor;
    op_rgb : sg_blend_op;
    src_factor_alpha : sg_blend_factor;
    dst_factor_alpha : sg_blend_factor;
    op_alpha : sg_blend_op;
}

sg_color_target_state :: struct {
    pixel_format : sg_pixel_format;
    write_mask : sg_color_mask;
    blend : sg_blend_state;
}

sg_pipeline_desc :: struct {
    _ : u32;
    compute : bool;
    shader : sg_shader;
    layout : sg_vertex_layout_state;
    depth : sg_depth_state;
    stencil : sg_stencil_state;
    color_count : s32;
    colors : [8]sg_color_target_state;
    primitive_type : sg_primitive_type;
    index_type : sg_index_type;
    cull_mode : sg_cull_mode;
    face_winding : sg_face_winding;
    sample_count : s32;
    blend_color : sg_color;
    alpha_to_coverage_enabled : bool;
    label : *u8;
    _ : u32;
}

sg_buffer_view_desc :: struct {
    buffer : sg_buffer;
    offset : s32;
}

sg_image_view_desc :: struct {
    image : sg_image;
    mip_level : s32;
    slice : s32;
}

sg_texture_view_range :: struct {
    base : s32;
    count : s32;
}

sg_texture_view_desc :: struct {
    image : sg_image;
    mip_levels : sg_texture_view_range;
    slices : sg_texture_view_range;
}

sg_view_desc :: struct {
    _ : u32;
    texture : sg_texture_view_desc;
    storage_buffer : sg_buffer_view_desc;
    storage_image : sg_image_view_desc;
    color_attachment : sg_image_view_desc;
    resolve_attachment : sg_image_view_desc;
    depth_stencil_attachment : sg_image_view_desc;
    label : *u8;
    _ : u32;
}

sg_draw_indirect_args :: struct {
    num_elements : u32;
    num_instances : u32;
    base_element : u32;
    base_instance : u32;
}

sg_draw_indirect_indexed_args :: struct {
    num_elements : u32;
    num_instances : u32;
    base_element : u32;
    base_vertex : s32;
    base_instance : u32;
}

sg_dispatch_indirect_args :: struct {
    num_groups_x : u32;
    num_groups_y : u32;
    num_groups_z : u32;
}

sg_trace_hooks :: struct {
    user_data : *void;
    reset_state_cache : (a0: *void) #c_call;
    make_buffer : (a0: *sg_buffer_desc, a1: sg_buffer, a2: *void) #c_call;
    make_image : (a0: *sg_image_desc, a1: sg_image, a2: *void) #c_call;
    make_sampler : (a0: *sg_sampler_desc, a1: sg_sampler, a2: *void) #c_call;
    make_shader : (a0: *sg_shader_desc, a1: sg_shader, a2: *void) #c_call;
    make_pipeline : (a0: *sg_pipeline_desc, a1: sg_pipeline, a2: *void) #c_call;
    make_view : (a0: *sg_view_desc, a1: sg_view, a2: *void) #c_call;
    destroy_buffer : (a0: sg_buffer, a1: *void) #c_call;
    destroy_image : (a0: sg_image, a1: *void) #c_call;
    destroy_sampler : (a0: sg_sampler, a1: *void) #c_call;
    destroy_shader : (a0: sg_shader, a1: *void) #c_call;
    destroy_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    destroy_view : (a0: sg_view, a1: *void) #c_call;
    write_buffer_transient : (a0: *sg_write_buffer_desc, a1: *void) #c_call;
    write_image_transient : (a0: *sg_write_image_desc, a1: *void) #c_call;
    write_buffer_unsealed : (a0: *sg_write_buffer_desc, a1: *void) #c_call;
    write_image_unsealed : (a0: *sg_write_image_desc, a1: *void) #c_call;
    seal_buffer : (a0: sg_buffer, a1: *void) #c_call;
    seal_image : (a0: sg_image, a1: *void) #c_call;
    copy_buffer_to_buffer : (a0: *sg_copy_buffer_to_buffer_desc, a1: *void) #c_call;
    copy_buffer_to_image : (a0: *sg_copy_buffer_to_image_desc, a1: *void) #c_call;
    copy_image_to_image : (a0: *sg_copy_image_to_image_desc, a1: *void) #c_call;
    begin_pass : (a0: *sg_pass, a1: *void) #c_call;
    apply_viewport : (a0: s32, a1: s32, a2: s32, a3: s32, a4: bool, a5: *void) #c_call;
    apply_scissor_rect : (a0: s32, a1: s32, a2: s32, a3: s32, a4: bool, a5: *void) #c_call;
    apply_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    apply_bindings : (a0: *sg_bindings, a1: *void) #c_call;
    apply_uniforms : (a0: s32, a1: *sg_range, a2: *void) #c_call;
    apply_stencil_ref : (a0: u8, a1: *void) #c_call;
    apply_blend_color : (a0: sg_color, a1: *void) #c_call;
    draw : (a0: s32, a1: s32, a2: s32, a3: *void) #c_call;
    draw_ex : (a0: s32, a1: s32, a2: s32, a3: s32, a4: s32, a5: *void) #c_call;
    draw_indirect : (a0: sg_buffer, a1: s32, a2: *void) #c_call;
    dispatch : (a0: s32, a1: s32, a2: s32, a3: *void) #c_call;
    dispatch_indirect : (a0: sg_buffer, a1: s32, a2: *void) #c_call;
    end_pass : (a0: *void) #c_call;
    commit : (a0: *void) #c_call;
    alloc_buffer : (a0: sg_buffer, a1: *void) #c_call;
    alloc_image : (a0: sg_image, a1: *void) #c_call;
    alloc_sampler : (a0: sg_sampler, a1: *void) #c_call;
    alloc_shader : (a0: sg_shader, a1: *void) #c_call;
    alloc_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    alloc_view : (a0: sg_view, a1: *void) #c_call;
    dealloc_buffer : (a0: sg_buffer, a1: *void) #c_call;
    dealloc_image : (a0: sg_image, a1: *void) #c_call;
    dealloc_sampler : (a0: sg_sampler, a1: *void) #c_call;
    dealloc_shader : (a0: sg_shader, a1: *void) #c_call;
    dealloc_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    dealloc_view : (a0: sg_view, a1: *void) #c_call;
    init_buffer : (a0: sg_buffer, a1: *sg_buffer_desc, a2: *void) #c_call;
    init_image : (a0: sg_image, a1: *sg_image_desc, a2: *void) #c_call;
    init_sampler : (a0: sg_sampler, a1: *sg_sampler_desc, a2: *void) #c_call;
    init_shader : (a0: sg_shader, a1: *sg_shader_desc, a2: *void) #c_call;
    init_pipeline : (a0: sg_pipeline, a1: *sg_pipeline_desc, a2: *void) #c_call;
    init_view : (a0: sg_view, a1: *sg_view_desc, a2: *void) #c_call;
    uninit_buffer : (a0: sg_buffer, a1: *void) #c_call;
    uninit_image : (a0: sg_image, a1: *void) #c_call;
    uninit_sampler : (a0: sg_sampler, a1: *void) #c_call;
    uninit_shader : (a0: sg_shader, a1: *void) #c_call;
    uninit_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    uninit_view : (a0: sg_view, a1: *void) #c_call;
    fail_buffer : (a0: sg_buffer, a1: *void) #c_call;
    fail_image : (a0: sg_image, a1: *void) #c_call;
    fail_sampler : (a0: sg_sampler, a1: *void) #c_call;
    fail_shader : (a0: sg_shader, a1: *void) #c_call;
    fail_pipeline : (a0: sg_pipeline, a1: *void) #c_call;
    fail_view : (a0: sg_view, a1: *void) #c_call;
    push_debug_group : (a0: *u8, a1: *void) #c_call;
    pop_debug_group : (a0: *void) #c_call;
}

sg_slot_info :: struct {
    state : sg_resource_state;
    res_id : u32;
    uninit_count : u32;
}

sg_buffer_info :: struct {
    slot : sg_slot_info;
    num_slots : s32;
    active_slot : s32;
}

sg_image_info :: struct {
    slot : sg_slot_info;
    num_slots : s32;
    active_slot : s32;
    has_content : bool;
}

sg_sampler_info :: struct {
    slot : sg_slot_info;
}

sg_shader_info :: struct {
    slot : sg_slot_info;
}

sg_pipeline_info :: struct {
    slot : sg_slot_info;
}

sg_view_info :: struct {
    slot : sg_slot_info;
}

sg_frame_stats_gl :: struct {
    num_bind_buffer : u32;
    num_active_texture : u32;
    num_bind_texture : u32;
    num_bind_sampler : u32;
    num_bind_image_texture : u32;
    num_use_program : u32;
    num_render_state : u32;
    num_vertex_attrib_pointer : u32;
    num_vertex_attrib_divisor : u32;
    num_enable_vertex_attrib_array : u32;
    num_disable_vertex_attrib_array : u32;
    num_uniform : u32;
    num_memory_barriers : u32;
}

sg_frame_stats_d3d11_pass :: struct {
    num_om_set_render_targets : u32;
    num_clear_render_target_view : u32;
    num_clear_depth_stencil_view : u32;
    num_resolve_subresource : u32;
}

sg_frame_stats_d3d11_pipeline :: struct {
    num_rs_set_state : u32;
    num_om_set_depth_stencil_state : u32;
    num_om_set_blend_state : u32;
    num_ia_set_primitive_topology : u32;
    num_ia_set_input_layout : u32;
    num_vs_set_shader : u32;
    num_vs_set_constant_buffers : u32;
    num_ps_set_shader : u32;
    num_ps_set_constant_buffers : u32;
    num_cs_set_shader : u32;
    num_cs_set_constant_buffers : u32;
}

sg_frame_stats_d3d11_bindings :: struct {
    num_ia_set_vertex_buffers : u32;
    num_ia_set_index_buffer : u32;
    num_vs_set_shader_resources : u32;
    num_vs_set_samplers : u32;
    num_ps_set_shader_resources : u32;
    num_ps_set_samplers : u32;
    num_cs_set_shader_resources : u32;
    num_cs_set_samplers : u32;
    num_cs_set_unordered_access_views : u32;
    num_om_set_rts_and_uavs : u32;
}

sg_frame_stats_d3d11_draw :: struct {
    num_draw_indexed_instanced : u32;
    num_draw_indexed : u32;
    num_draw_instanced : u32;
    num_draw : u32;
    num_draw_indexed_instanced_indirect : u32;
    num_draw_instanced_indirect : u32;
}

sg_frame_stats_d3d11_dispatch :: struct {
    num_dispatch : u32;
    num_dispatch_indirect : u32;
}

sg_frame_stats_d3d11 :: struct {
    pass : sg_frame_stats_d3d11_pass;
    pipeline : sg_frame_stats_d3d11_pipeline;
    bindings : sg_frame_stats_d3d11_bindings;
    draw : sg_frame_stats_d3d11_draw;
    dispatch : sg_frame_stats_d3d11_dispatch;
    num_update_subresource : u32;
    num_copy_subresource_region : u32;
    num_map : u32;
    num_unmap : u32;
}

sg_frame_stats_metal_idpool :: struct {
    num_added : u32;
    num_released : u32;
    num_garbage_collected : u32;
}

sg_frame_stats_metal_pipeline :: struct {
    num_set_blend_color : u32;
    num_set_cull_mode : u32;
    num_set_front_facing_winding : u32;
    num_set_stencil_reference_value : u32;
    num_set_depth_bias : u32;
    num_set_render_pipeline_state : u32;
    num_set_depth_stencil_state : u32;
}

sg_frame_stats_metal_bindings :: struct {
    num_set_vertex_buffer : u32;
    num_set_vertex_buffer_offset : u32;
    num_skip_redundant_vertex_buffer : u32;
    num_set_vertex_texture : u32;
    num_skip_redundant_vertex_texture : u32;
    num_set_vertex_sampler_state : u32;
    num_skip_redundant_vertex_sampler_state : u32;
    num_set_fragment_buffer : u32;
    num_set_fragment_buffer_offset : u32;
    num_skip_redundant_fragment_buffer : u32;
    num_set_fragment_texture : u32;
    num_skip_redundant_fragment_texture : u32;
    num_set_fragment_sampler_state : u32;
    num_skip_redundant_fragment_sampler_state : u32;
    num_set_compute_buffer : u32;
    num_set_compute_buffer_offset : u32;
    num_skip_redundant_compute_buffer : u32;
    num_set_compute_texture : u32;
    num_skip_redundant_compute_texture : u32;
    num_set_compute_sampler_state : u32;
    num_skip_redundant_compute_sampler_state : u32;
}

sg_frame_stats_metal_uniforms :: struct {
    num_set_vertex_buffer_offset : u32;
    num_set_fragment_buffer_offset : u32;
    num_set_compute_buffer_offset : u32;
}

sg_frame_stats_metal :: struct {
    idpool : sg_frame_stats_metal_idpool;
    pipeline : sg_frame_stats_metal_pipeline;
    bindings : sg_frame_stats_metal_bindings;
    uniforms : sg_frame_stats_metal_uniforms;
}

sg_frame_stats_wgpu_uniforms :: struct {
    num_set_bindgroup : u32;
    size_write_buffer : u32;
}

sg_frame_stats_wgpu_bindings :: struct {
    num_set_vertex_buffer : u32;
    num_skip_redundant_vertex_buffer : u32;
    num_set_index_buffer : u32;
    num_skip_redundant_index_buffer : u32;
    num_create_bindgroup : u32;
    num_discard_bindgroup : u32;
    num_set_bindgroup : u32;
    num_skip_redundant_bindgroup : u32;
    num_bindgroup_cache_hits : u32;
    num_bindgroup_cache_misses : u32;
    num_bindgroup_cache_collisions : u32;
    num_bindgroup_cache_invalidates : u32;
    num_bindgroup_cache_hash_vs_key_mismatch : u32;
}

sg_frame_stats_wgpu :: struct {
    uniforms : sg_frame_stats_wgpu_uniforms;
    bindings : sg_frame_stats_wgpu_bindings;
}

sg_frame_stats_vk :: struct {
    num_cmd_pipeline_barrier : u32;
    num_allocate_memory : u32;
    num_free_memory : u32;
    size_allocate_memory : u32;
    num_delete_queue_added : u32;
    num_delete_queue_collected : u32;
    num_cmd_copy_buffer : u32;
    num_cmd_copy_buffer_to_image : u32;
    num_cmd_copy_image : u32;
    num_cmd_set_descriptor_buffer_offsets : u32;
    size_descriptor_buffer_writes : u32;
}

sg_frame_resource_stats :: struct {
    allocated : u32;
    deallocated : u32;
    inited : u32;
    uninited : u32;
}

sg_total_resource_stats :: struct {
    alive : u32;
    free : u32;
    allocated : u32;
    deallocated : u32;
    inited : u32;
    uninited : u32;
}

sg_total_stats :: struct {
    buffers : sg_total_resource_stats;
    images : sg_total_resource_stats;
    samplers : sg_total_resource_stats;
    views : sg_total_resource_stats;
    shaders : sg_total_resource_stats;
    pipelines : sg_total_resource_stats;
}

sg_frame_stats :: struct {
    frame_index : u32;
    num_passes : u32;
    num_apply_viewport : u32;
    num_apply_scissor_rect : u32;
    num_apply_pipeline : u32;
    num_apply_stencil_ref : u32;
    num_apply_blend_color : u32;
    num_apply_bindings : u32;
    num_apply_uniforms : u32;
    num_draw : u32;
    num_draw_ex : u32;
    num_draw_indirect : u32;
    num_dispatch : u32;
    num_dispatch_indirect : u32;
    num_write_buffer_transient : u32;
    num_write_image_transient : u32;
    num_write_buffer_unsealed : u32;
    num_write_image_unsealed : u32;
    num_seal_buffer : u32;
    num_seal_image : u32;
    num_copy_buffer_to_buffer : u32;
    num_copy_buffer_to_image : u32;
    num_copy_image_to_image : u32;
    size_apply_uniforms : u32;
    size_copy_buffer_to_buffer : u32;
    size_copy_buffer_to_image : u32;
    size_copy_image_to_image : u32;
    buffers : sg_frame_resource_stats;
    images : sg_frame_resource_stats;
    samplers : sg_frame_resource_stats;
    views : sg_frame_resource_stats;
    shaders : sg_frame_resource_stats;
    pipelines : sg_frame_resource_stats;
    gl : sg_frame_stats_gl;
    d3d11 : sg_frame_stats_d3d11;
    metal : sg_frame_stats_metal;
    wgpu : sg_frame_stats_wgpu;
    vk : sg_frame_stats_vk;
}

sg_stats :: struct {
    prev_frame : sg_frame_stats;
    cur_frame : sg_frame_stats;
    total : sg_total_stats;
}

sg_log_item :: enum u32 {
    OK;
    MALLOC_FAILED;
    GL_TEXTURE_FORMAT_NOT_SUPPORTED;
    GL_3D_TEXTURES_NOT_SUPPORTED;
    GL_ARRAY_TEXTURES_NOT_SUPPORTED;
    GL_STORAGEBUFFER_GLSL_BINDING_OUT_OF_RANGE;
    GL_STORAGEIMAGE_GLSL_BINDING_OUT_OF_RANGE;
    GL_SHADER_COMPILATION_FAILED;
    GL_SHADER_LINKING_FAILED;
    GL_VERTEX_ATTRIBUTE_NOT_FOUND_IN_SHADER;
    GL_UNIFORMBLOCK_NAME_NOT_FOUND_IN_SHADER;
    GL_IMAGE_SAMPLER_NAME_NOT_FOUND_IN_SHADER;
    GL_FRAMEBUFFER_STATUS_UNDEFINED;
    GL_FRAMEBUFFER_STATUS_INCOMPLETE_ATTACHMENT;
    GL_FRAMEBUFFER_STATUS_INCOMPLETE_MISSING_ATTACHMENT;
    GL_FRAMEBUFFER_STATUS_UNSUPPORTED;
    GL_FRAMEBUFFER_STATUS_INCOMPLETE_MULTISAMPLE;
    GL_FRAMEBUFFER_STATUS_UNKNOWN;
    GL_APPLE_PIXEL_UNPACK_OFFSET_BUG;
    D3D11_FEATURE_LEVEL_0_DETECTED;
    D3D11_CREATE_BUFFER_FAILED;
    D3D11_CREATE_BUFFER_SRV_FAILED;
    D3D11_CREATE_BUFFER_UAV_FAILED;
    D3D11_CREATE_DEPTH_TEXTURE_UNSUPPORTED_PIXEL_FORMAT;
    D3D11_CREATE_DEPTH_TEXTURE_FAILED;
    D3D11_CREATE_2D_TEXTURE_UNSUPPORTED_PIXEL_FORMAT;
    D3D11_CREATE_2D_TEXTURE_FAILED;
    D3D11_CREATE_2D_SRV_FAILED;
    D3D11_CREATE_3D_TEXTURE_UNSUPPORTED_PIXEL_FORMAT;
    D3D11_CREATE_3D_TEXTURE_FAILED;
    D3D11_CREATE_3D_SRV_FAILED;
    D3D11_CREATE_MSAA_TEXTURE_FAILED;
    D3D11_CREATE_SAMPLER_STATE_FAILED;
    D3D11_UNIFORMBLOCK_HLSL_REGISTER_B_OUT_OF_RANGE;
    D3D11_STORAGEBUFFER_HLSL_REGISTER_T_OUT_OF_RANGE;
    D3D11_STORAGEBUFFER_HLSL_REGISTER_U_OUT_OF_RANGE;
    D3D11_IMAGE_HLSL_REGISTER_T_OUT_OF_RANGE;
    D3D11_STORAGEIMAGE_HLSL_REGISTER_U_OUT_OF_RANGE;
    D3D11_SAMPLER_HLSL_REGISTER_S_OUT_OF_RANGE;
    D3D11_LOAD_D3DCOMPILER_47_DLL_FAILED;
    D3D11_SHADER_COMPILATION_FAILED;
    D3D11_SHADER_COMPILATION_OUTPUT;
    D3D11_CREATE_CONSTANT_BUFFER_FAILED;
    D3D11_CREATE_INPUT_LAYOUT_FAILED;
    D3D11_CREATE_RASTERIZER_STATE_FAILED;
    D3D11_CREATE_DEPTH_STENCIL_STATE_FAILED;
    D3D11_CREATE_BLEND_STATE_FAILED;
    D3D11_CREATE_RTV_FAILED;
    D3D11_CREATE_DSV_FAILED;
    D3D11_CREATE_UAV_FAILED;
    D3D11_MAP_FOR_WRITE_BUFFER_TRANSIENT_FAILED;
    METAL_CREATE_BUFFER_FAILED;
    METAL_TEXTURE_FORMAT_NOT_SUPPORTED;
    METAL_CREATE_TEXTURE_FAILED;
    METAL_CREATE_SAMPLER_FAILED;
    METAL_SHADER_COMPILATION_FAILED;
    METAL_SHADER_CREATION_FAILED;
    METAL_SHADER_COMPILATION_OUTPUT;
    METAL_SHADER_ENTRY_NOT_FOUND;
    METAL_UNIFORMBLOCK_MSL_BUFFER_SLOT_OUT_OF_RANGE;
    METAL_STORAGEBUFFER_MSL_BUFFER_SLOT_OUT_OF_RANGE;
    METAL_STORAGEIMAGE_MSL_TEXTURE_SLOT_OUT_OF_RANGE;
    METAL_IMAGE_MSL_TEXTURE_SLOT_OUT_OF_RANGE;
    METAL_SAMPLER_MSL_SAMPLER_SLOT_OUT_OF_RANGE;
    METAL_CREATE_CPS_FAILED;
    METAL_CREATE_CPS_OUTPUT;
    METAL_CREATE_RPS_FAILED;
    METAL_CREATE_RPS_OUTPUT;
    METAL_CREATE_DSS_FAILED;
    METAL_CREATE_TEXTUREVIEW_FAILED;
    WGPU_BINDGROUPS_POOL_EXHAUSTED;
    WGPU_BINDGROUPSCACHE_SIZE_GREATER_ONE;
    WGPU_BINDGROUPSCACHE_SIZE_POW2;
    WGPU_CREATEBINDGROUP_FAILED;
    WGPU_CREATE_BUFFER_FAILED;
    WGPU_CREATE_TEXTURE_FAILED;
    WGPU_CREATE_TEXTURE_VIEW_FAILED;
    WGPU_CREATE_SAMPLER_FAILED;
    WGPU_CREATE_SHADER_MODULE_FAILED;
    WGPU_SHADER_CREATE_BINDGROUP_LAYOUT_FAILED;
    WGPU_UNIFORMBLOCK_WGSL_GROUP0_BINDING_OUT_OF_RANGE;
    WGPU_TEXTURE_WGSL_GROUP1_BINDING_OUT_OF_RANGE;
    WGPU_STORAGEBUFFER_WGSL_GROUP1_BINDING_OUT_OF_RANGE;
    WGPU_STORAGEIMAGE_WGSL_GROUP1_BINDING_OUT_OF_RANGE;
    WGPU_SAMPLER_WGSL_GROUP1_BINDING_OUT_OF_RANGE;
    WGPU_CREATE_PIPELINE_LAYOUT_FAILED;
    WGPU_CREATE_RENDER_PIPELINE_FAILED;
    WGPU_CREATE_COMPUTE_PIPELINE_FAILED;
    VULKAN_REQUIRED_EXTENSION_FUNCTION_MISSING;
    VULKAN_ALLOC_DEVICE_MEMORY_NO_SUITABLE_MEMORY_TYPE;
    VULKAN_ALLOCATE_MEMORY_FAILED;
    VULKAN_ALLOC_BUFFER_DEVICE_MEMORY_FAILED;
    VULKAN_ALLOC_IMAGE_DEVICE_MEMORY_FAILED;
    VULKAN_DELETE_QUEUE_EXHAUSTED;
    VULKAN_STAGING_CREATE_BUFFER_FAILED;
    VULKAN_STAGING_ALLOCATE_MEMORY_FAILED;
    VULKAN_STAGING_BIND_BUFFER_MEMORY_FAILED;
    VULKAN_STAGING_TRANSIENT_BUFFER_OVERFLOW;
    VULKAN_STAGING_IMAGE_ROW_PITCH_GREATER_STAGING_BUFFER;
    VULKAN_CREATE_SHARED_BUFFER_FAILED;
    VULKAN_ALLOCATE_SHARED_BUFFER_MEMORY_FAILED;
    VULKAN_BIND_SHARED_BUFFER_MEMORY_FAILED;
    VULKAN_MAP_SHARED_BUFFER_MEMORY_FAILED;
    VULKAN_CREATE_BUFFER_FAILED;
    VULKAN_BIND_BUFFER_MEMORY_FAILED;
    VULKAN_CREATE_IMAGE_FAILED;
    VULKAN_BIND_IMAGE_MEMORY_FAILED;
    VULKAN_CREATE_SHADER_MODULE_FAILED;
    VULKAN_UNIFORMBLOCK_SPIRV_SET0_BINDING_OUT_OF_RANGE;
    VULKAN_TEXTURE_SPIRV_SET1_BINDING_OUT_OF_RANGE;
    VULKAN_STORAGEBUFFER_SPIRV_SET1_BINDING_OUT_OF_RANGE;
    VULKAN_STORAGEIMAGE_SPIRV_SET1_BINDING_OUT_OF_RANGE;
    VULKAN_SAMPLER_SPIRV_SET1_BINDING_OUT_OF_RANGE;
    VULKAN_CREATE_DESCRIPTOR_SET_LAYOUT_FAILED;
    VULKAN_SHADER_UNIFORM_DESCRIPTOR_SET_SIZE_VS_CACHE_SIZE;
    VULKAN_CREATE_PIPELINE_LAYOUT_FAILED;
    VULKAN_CREATE_GRAPHICS_PIPELINE_FAILED;
    VULKAN_CREATE_COMPUTE_PIPELINE_FAILED;
    VULKAN_CREATE_IMAGE_VIEW_FAILED;
    VULKAN_VIEW_MAX_DESCRIPTOR_SIZE;
    VULKAN_CREATE_SAMPLER_FAILED;
    VULKAN_SAMPLER_MAX_DESCRIPTOR_SIZE;
    VULKAN_WAIT_FOR_FENCE_FAILED;
    VULKAN_UNIFORM_BUFFER_OVERFLOW;
    VULKAN_DESCRIPTOR_BUFFER_OVERFLOW;
    IDENTICAL_COMMIT_LISTENER;
    COMMIT_LISTENER_ARRAY_FULL;
    TRACE_HOOKS_NOT_ENABLED;
    DEALLOC_BUFFER_INVALID_STATE;
    DEALLOC_IMAGE_INVALID_STATE;
    DEALLOC_SAMPLER_INVALID_STATE;
    DEALLOC_SHADER_INVALID_STATE;
    DEALLOC_PIPELINE_INVALID_STATE;
    DEALLOC_VIEW_INVALID_STATE;
    INIT_BUFFER_INVALID_STATE;
    INIT_IMAGE_INVALID_STATE;
    INIT_SAMPLER_INVALID_STATE;
    INIT_SHADER_INVALID_STATE;
    INIT_PIPELINE_INVALID_STATE;
    INIT_VIEW_INVALID_STATE;
    UNINIT_BUFFER_INVALID_STATE;
    UNINIT_IMAGE_INVALID_STATE;
    UNINIT_SAMPLER_INVALID_STATE;
    UNINIT_SHADER_INVALID_STATE;
    UNINIT_PIPELINE_INVALID_STATE;
    UNINIT_VIEW_INVALID_STATE;
    FAIL_BUFFER_INVALID_STATE;
    FAIL_IMAGE_INVALID_STATE;
    FAIL_SAMPLER_INVALID_STATE;
    FAIL_SHADER_INVALID_STATE;
    FAIL_PIPELINE_INVALID_STATE;
    FAIL_VIEW_INVALID_STATE;
    BUFFER_POOL_EXHAUSTED;
    IMAGE_POOL_EXHAUSTED;
    SAMPLER_POOL_EXHAUSTED;
    SHADER_POOL_EXHAUSTED;
    PIPELINE_POOL_EXHAUSTED;
    VIEW_POOL_EXHAUSTED;
    BEGINPASS_TOO_MANY_COLOR_ATTACHMENTS;
    BEGINPASS_TOO_MANY_RESOLVE_ATTACHMENTS;
    BEGINPASS_ATTACHMENTS_ALIVE;
    DRAW_WITHOUT_BINDINGS;
    WRITE_BUFFER_TRANSIENT_BUFFER_ALIVE;
    WRITE_BUFFER_TRANSIENT_BUFFER_VALID;
    WRITE_IMAGE_TRANSIENT_IMAGE_ALIVE;
    WRITE_IMAGE_TRANSIENT_IMAGE_VALID;
    WRITE_BUFFER_UNSEALED_BUFFER_ALIVE;
    WRITE_BUFFER_UNSEALED_BUFFER_UNSEALED;
    WRITE_IMAGE_UNSEALED_IMAGE_ALIVE;
    WRITE_IMAGE_UNSEALED_IMAGE_UNSEALED;
    SEAL_BUFFER_ALIVE;
    SEAL_IMAGE_ALIVE;
    COPY_BUFFER_TO_BUFFER_SRC_ALIVE;
    COPY_BUFFER_TO_BUFFER_DST_ALIVE;
    COPY_BUFFER_TO_BUFFER_SRC_VALID;
    COPY_BUFFER_TO_BUFFER_DST_VALID;
    COPY_BUFFER_TO_IMAGE_SRC_ALIVE;
    COPY_BUFFER_TO_IMAGE_DST_ALIVE;
    COPY_BUFFER_TO_IMAGE_SRC_VALID;
    COPY_BUFFER_TO_IMAGE_DST_VALID;
    COPY_IMAGE_TO_IMAGE_SRC_ALIVE;
    COPY_IMAGE_TO_IMAGE_DST_ALIVE;
    COPY_IMAGE_TO_IMAGE_SRC_VALID;
    COPY_IMAGE_TO_IMAGE_DST_VALID;
    DRAW_INDIRECT_BUFFER_ALIVE;
    DISPATCH_INDIRECT_BUFFER_ALIVE;
    SHADERDESC_TOO_MANY_VERTEXSTAGE_TEXTURES;
    SHADERDESC_TOO_MANY_FRAGMENTSTAGE_TEXTURES;
    SHADERDESC_TOO_MANY_COMPUTESTAGE_TEXTURES;
    SHADERDESC_TOO_MANY_VERTEXSTAGE_STORAGEBUFFERS;
    SHADERDESC_TOO_MANY_FRAGMENTSTAGE_STORAGEBUFFERS;
    SHADERDESC_TOO_MANY_COMPUTESTAGE_STORAGEBUFFERS;
    SHADERDESC_TOO_MANY_VERTEXSTAGE_STORAGEIMAGES;
    SHADERDESC_TOO_MANY_FRAGMENTSTAGE_STORAGEIMAGES;
    SHADERDESC_TOO_MANY_COMPUTESTAGE_STORAGEIMAGES;
    SHADERDESC_TOO_MANY_VERTEXSTAGE_TEXTURESAMPLERPAIRS;
    SHADERDESC_TOO_MANY_FRAGMENTSTAGE_TEXTURESAMPLERPAIRS;
    SHADERDESC_TOO_MANY_COMPUTESTAGE_TEXTURESAMPLERPAIRS;
    VALIDATE_BUFFERDESC_CANARY;
    VALIDATE_BUFFERDESC_EXPECT_NONZERO_SIZE;
    VALIDATE_BUFFERDESC_STAGING_VS_VERTEXBUFFER;
    VALIDATE_BUFFERDESC_STAGING_VS_INDEXBUFFER;
    VALIDATE_BUFFERDESC_STAGING_VS_STORAGEBUFFER;
    VALIDATE_BUFFERDESC_STAGING_VS_INDIRECTBUFFER;
    VALIDATE_BUFFERDESC_STAGING_VS_INJECTED;
    VALIDATE_BUFFERDESC_STAGING_VS_COPYDST;
    VALIDATE_BUFFERDESC_STAGING_VS_INITIALDATA;
    VALIDATE_BUFFERDESC_STAGING_COPYSRC;
    VALIDATE_BUFFERDESC_SEPARATE_BUFFER_TYPES;
    VALIDATE_BUFFERDESC_WRITEUNSEALED_VS_WRITETRANSIENT;
    VALIDATE_BUFFERDESC_WRITEUNSEALED_VS_STAGING;
    VALIDATE_BUFFERDESC_WRITEUNSEALED_VS_INITIALDATA;
    VALIDATE_BUFFERDESC_WRITETRANSIENT_VS_COPYDST;
    VALIDATE_BUFFERDESC_WRITETRANSIENT_VS_INITIALDATA;
    VALIDATE_BUFFERDESC_WRITETRANSIENT_VS_INJECTED;
    VALIDATE_BUFFERDESC_EXPECT_MATCHING_DATA_SIZE;
    VALIDATE_BUFFERDESC_EXPECT_ZERO_DATA_SIZE;
    VALIDATE_BUFFERDESC_EXPECT_DATA;
    VALIDATE_BUFFERDESC_STORAGEBUFFER_SUPPORTED;
    VALIDATE_BUFFERDESC_STORAGEBUFFER_SIZE_MULTIPLE_4;
    VALIDATE_BUFFERDESC_INDIRECTBUFFER_SUPPORTED;
    VALIDATE_BUFFERDESC_INDIRECTBUFFER_SIZE_MULTIPLE_4;
    VALIDATE_IMAGEDESC_DATA_SIZE;
    VALIDATE_IMAGEDESC_CANARY;
    VALIDATE_IMAGEDESC_ANY_ATTACHMENT_VS_COPYDST;
    VALIDATE_IMAGEDESC_ANY_ATTACHMENT_VS_INITIALDATA;
    VALIDATE_IMAGEDESC_ANY_ATTACHMENT_VS_WRITETRANSIENT;
    VALIDATE_IMAGEDESC_ANY_ATTACHMENT_VS_WRITEUNSEALED;
    VALIDATE_IMAGEDESC_COLOR_ATTACHMENT_PIXELFORMAT;
    VALIDATE_IMAGEDESC_COLOR_ATTACHMENT_VS_DEPTHSTENCIL_ATTACHMENT;
    VALIDATE_IMAGEDESC_RESOLVE_ATTACHMENT_EXPECT_NO_MSAA;
    VALIDATE_IMAGEDESC_RESOLVE_ATTACHMENT_VS_DEPTHSTENCIL_ATTACHMENT;
    VALIDATE_IMAGEDESC_DEPTHFORMAT_VS_INITIALDATA;
    VALIDATE_IMAGEDESC_DEPTHFORMAT_VS_WRITEUNSEALED;
    VALIDATE_IMAGEDESC_DEPTHFORMAT_3D_IMAGE;
    VALIDATE_IMAGEDESC_DEPTHFORMAT_ATTACHMENT_OR_COPYDST;
    VALIDATE_IMAGEDESC_DEPTHSTENCIL_ATTACHMENT_PIXELFORMAT;
    VALIDATE_IMAGEDESC_DEPTHSTENCIL_ATTACHMENT_VS_STORAGEIMAGE;
    VALIDATE_IMAGEDESC_STORAGEIMAGE_VS_WRITETRANSIENT;
    VALIDATE_IMAGEDESC_WRITETRANSIENT_VS_COPYDST;
    VALIDATE_IMAGEDESC_WRITETRANSIENT_VS_INITIALDATA;
    VALIDATE_IMAGEDESC_WRITETRANSIENT_VS_INJECTED;
    VALIDATE_IMAGEDESC_WRITEUNSEALED_VS_INITIALDATA;
    VALIDATE_IMAGEDESC_WRITEUNSEALED_VS_WRITETRANSIENT;
    VALIDATE_IMAGEDESC_INITIAL_DATA_REQUIRED;
    VALIDATE_IMAGEDESC_INJECTED_EXPECT_NO_DATA;
    VALIDATE_IMAGEDESC_NO_DATA_BUT_SIZE_SET;
    VALIDATE_IMAGEDESC_IMAGETYPE_2D_NUMSLICES;
    VALIDATE_IMAGEDESC_IMAGETYPE_CUBE_NUMSLICES;
    VALIDATE_IMAGEDESC_IMAGETYPE_ARRAY_NUMSLICES;
    VALIDATE_IMAGEDESC_IMAGETYPE_3D_NUMSLICES;
    VALIDATE_IMAGEDESC_WIDTH;
    VALIDATE_IMAGEDESC_HEIGHT;
    VALIDATE_IMAGEDESC_NUM_MIPMAPS;
    VALIDATE_IMAGEDESC_MSAA_BUT_NO_ATTACHMENT;
    VALIDATE_IMAGEDESC_ATTACHMENT_PIXELFORMAT;
    VALIDATE_IMAGEDESC_ATTACHMENT_MSAA_VS_COPY;
    VALIDATE_IMAGEDESC_ATTACHMENT_NO_MSAA_SUPPORT;
    VALIDATE_IMAGEDESC_ATTACHMENT_MSAA_NUM_MIPMAPS;
    VALIDATE_IMAGEDESC_ATTACHMENT_MSAA_3D_IMAGE;
    VALIDATE_IMAGEDESC_ATTACHMENT_MSAA_CUBE_IMAGE;
    VALIDATE_IMAGEDESC_ATTACHMENT_MSAA_ARRAY_IMAGE;
    VALIDATE_IMAGEDESC_STORAGEIMAGE_PIXELFORMAT;
    VALIDATE_IMAGEDESC_STORAGEIMAGE_EXPECT_NO_MSAA;
    VALIDATE_SAMPLERDESC_CANARY;
    VALIDATE_SAMPLERDESC_ANISTROPIC_REQUIRES_LINEAR_FILTERING;
    VALIDATE_SHADERDESC_CANARY;
    VALIDATE_SHADERDESC_VERTEX_SOURCE;
    VALIDATE_SHADERDESC_FRAGMENT_SOURCE;
    VALIDATE_SHADERDESC_COMPUTE_SOURCE;
    VALIDATE_SHADERDESC_VERTEX_SOURCE_OR_BYTECODE;
    VALIDATE_SHADERDESC_FRAGMENT_SOURCE_OR_BYTECODE;
    VALIDATE_SHADERDESC_COMPUTE_SOURCE_OR_BYTECODE;
    VALIDATE_SHADERDESC_INVALID_SHADER_COMBO;
    VALIDATE_SHADERDESC_NO_BYTECODE_SIZE;
    VALIDATE_SHADERDESC_METAL_THREADS_PER_THREADGROUP_INITIALIZED;
    VALIDATE_SHADERDESC_METAL_THREADS_PER_THREADGROUP_MULTIPLE_32;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_NO_CONT_MEMBERS;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_SIZE_IS_ZERO;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_METAL_BUFFER_SLOT_COLLISION;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_HLSL_REGISTER_B_COLLISION;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_WGSL_GROUP0_BINDING_COLLISION;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_SPIRV_SET0_BINDING_COLLISION;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_NO_MEMBERS;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_UNIFORM_GLSL_NAME;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_SIZE_MISMATCH;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_ARRAY_COUNT;
    VALIDATE_SHADERDESC_UNIFORMBLOCK_STD140_ARRAY_TYPE;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_VERTEXSHADER_READWRITE;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_METAL_BUFFER_SLOT_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_HLSL_REGISTER_T_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_HLSL_REGISTER_U_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_GLSL_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_WGSL_GROUP1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEBUFFER_SPIRV_SET1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_EXPECT_COMPUTE_STAGE;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_METAL_TEXTURE_SLOT_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_HLSL_REGISTER_U_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_GLSL_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_WGSL_GROUP1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_STORAGEIMAGE_SPIRV_SET1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_TEXTURE_METAL_TEXTURE_SLOT_COLLISION;
    VALIDATE_SHADERDESC_VIEW_TEXTURE_HLSL_REGISTER_T_COLLISION;
    VALIDATE_SHADERDESC_VIEW_TEXTURE_WGSL_GROUP1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_VIEW_TEXTURE_SPIRV_SET1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_SAMPLER_METAL_SAMPLER_SLOT_COLLISION;
    VALIDATE_SHADERDESC_SAMPLER_HLSL_REGISTER_S_COLLISION;
    VALIDATE_SHADERDESC_SAMPLER_WGSL_GROUP1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_SAMPLER_SPIRV_SET1_BINDING_COLLISION;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_VIEW_SLOT_OUT_OF_RANGE;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_SAMPLER_SLOT_OUT_OF_RANGE;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_TEXTURE_STAGE_MISMATCH;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_EXPECT_TEXTURE_VIEW;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_SAMPLER_STAGE_MISMATCH;
    VALIDATE_SHADERDESC_TEXTURE_SAMPLER_PAIR_GLSL_NAME;
    VALIDATE_SHADERDESC_NONFILTERING_SAMPLER_REQUIRED;
    VALIDATE_SHADERDESC_COMPARISON_SAMPLER_REQUIRED;
    VALIDATE_SHADERDESC_TEXVIEW_NOT_REFERENCED_BY_TEXTURE_SAMPLER_PAIRS;
    VALIDATE_SHADERDESC_SAMPLER_NOT_REFERENCED_BY_TEXTURE_SAMPLER_PAIRS;
    VALIDATE_SHADERDESC_ATTR_STRING_TOO_LONG;
    VALIDATE_PIPELINEDESC_CANARY;
    VALIDATE_PIPELINEDESC_SHADER;
    VALIDATE_PIPELINEDESC_COMPUTE_SHADER_EXPECTED;
    VALIDATE_PIPELINEDESC_NO_COMPUTE_SHADER_EXPECTED;
    VALIDATE_PIPELINEDESC_NO_CONT_ATTRS;
    VALIDATE_PIPELINEDESC_ATTR_BASETYPE_MISMATCH;
    VALIDATE_PIPELINEDESC_ATTR_VERTEXFORMAT_INT10_N2_NOT_SUPPORTED;
    VALIDATE_PIPELINEDESC_LAYOUT_STRIDE4;
    VALIDATE_PIPELINEDESC_ATTR_SEMANTICS;
    VALIDATE_PIPELINEDESC_SHADER_READONLY_STORAGEBUFFERS;
    VALIDATE_PIPELINEDESC_SHADER_HLSL_REGISTER_U_VS_COLOR_COUNT;
    VALIDATE_PIPELINEDESC_SHADER_HLSL_REGISTER_U_LIMIT;
    VALIDATE_PIPELINEDESC_BLENDOP_MINMAX_REQUIRES_BLENDFACTOR_ONE;
    VALIDATE_PIPELINEDESC_DUAL_SOURCE_BLENDING_NOT_SUPPORTED;
    VALIDATE_PIPELINEDESC_DEPTH_FORMAT_NONE_BUT_DEPTH_WRITE_ENABLED;
    VALIDATE_PIPELINEDESC_DEPTH_FORMAT_NONE_COMPARE_FUNC_MISMATCH;
    VALIDATE_PIPELINEDESC_COLOR_COUNT;
    VALIDATE_VIEWDESC_CANARY;
    VALIDATE_VIEWDESC_UNIQUE_VIEWTYPE;
    VALIDATE_VIEWDESC_ANY_VIEWTYPE;
    VALIDATE_VIEWDESC_RESOURCE_ALIVE;
    VALIDATE_VIEWDESC_RESOURCE_VALID;
    VALIDATE_VIEWDESC_IMAGE_VALID_UNSEALED;
    VALIDATE_VIEWDESC_STORAGEBUFFER_OFFSET_VS_BUFFER_SIZE;
    VALIDATE_VIEWDESC_STORAGEBUFFER_OFFSET_MULTIPLE_256;
    VALIDATE_VIEWDESC_STORAGEBUFFER_USAGE;
    VALIDATE_VIEWDESC_STORAGEIMAGE_USAGE;
    VALIDATE_VIEWDESC_COLORATTACHMENT_USAGE;
    VALIDATE_VIEWDESC_RESOLVEATTACHMENT_USAGE;
    VALIDATE_VIEWDESC_DEPTHSTENCILATTACHMENT_USAGE;
    VALIDATE_VIEWDESC_IMAGE_MIPLEVEL;
    VALIDATE_VIEWDESC_IMAGE_2D_SLICE;
    VALIDATE_VIEWDESC_IMAGE_CUBEMAP_SLICE;
    VALIDATE_VIEWDESC_IMAGE_ARRAY_SLICE;
    VALIDATE_VIEWDESC_IMAGE_3D_SLICE;
    VALIDATE_VIEWDESC_TEXTURE_EXPECT_NO_MSAA;
    VALIDATE_VIEWDESC_TEXTURE_MIPLEVELS;
    VALIDATE_VIEWDESC_TEXTURE_2D_SLICES;
    VALIDATE_VIEWDESC_TEXTURE_CUBEMAP_SLICES;
    VALIDATE_VIEWDESC_TEXTURE_ARRAY_SLICES;
    VALIDATE_VIEWDESC_TEXTURE_3D_SLICES;
    VALIDATE_BEGINPASS_CANARY;
    VALIDATE_BEGINPASS_COMPUTEPASS_EXPECT_NO_ATTACHMENTS;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_WIDTH;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_WIDTH_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_HEIGHT;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_HEIGHT_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_SAMPLECOUNT;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_SAMPLECOUNT_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_COLORFORMAT;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_COLORFORMAT_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_EXPECT_DEPTHFORMAT_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_CURRENTDRAWABLE;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_CURRENTDRAWABLE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_DEPTHSTENCILTEXTURE;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_DEPTHSTENCILTEXTURE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_MSAACOLORTEXTURE;
    VALIDATE_BEGINPASS_SWAPCHAIN_METAL_EXPECT_MSAACOLORTEXTURE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_RENDERVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_RENDERVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_RESOLVEVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_RESOLVEVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_DEPTHSTENCILVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_D3D11_EXPECT_DEPTHSTENCILVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_RENDERVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_RENDERVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_RESOLVEVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_RESOLVEVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_DEPTHSTENCILVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_WGPU_EXPECT_DEPTHSTENCILVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_GL_EXPECT_FRAMEBUFFER_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERIMAGE;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERIMAGE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_DEPTHSTENCILIMAGE;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_DEPTHSTENCILIMAGE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_DEPTHSTENCILVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_DEPTHSTENCILVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RESOLVEIMAGE;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RESOLVEIMAGE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RESOLVEVIEW;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RESOLVEVIEW_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERFINISHEDSEMAPHORE;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_RENDERFINISHEDSEMAPHORE_NOTSET;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_PRESENTCOMPLETESEMAPHORE;
    VALIDATE_BEGINPASS_SWAPCHAIN_VULKAN_EXPECT_PRESENTCOMPLETESEMAPHORE_NOTSET;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEWS_CONTINUOUS;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_ALIVE;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_VALID;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_TYPE;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_IMAGE_ALIVE;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_IMAGE_VALID;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_SIZES;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_SAMPLECOUNT;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_SAMPLECOUNTS_EQUAL;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_INT_CLEARVALUE_RANGE;
    VALIDATE_BEGINPASS_COLORATTACHMENTVIEW_INT_CLEARVALUE_FRACTION;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_NO_COLORATTACHMENTVIEW;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_ALIVE;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_VALID;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_TYPE;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_IMAGE_ALIVE;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_IMAGE_VALID;
    VALIDATE_BEGINPASS_RESOLVEATTACHMENTVIEW_SIZES;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_ALIVE;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_VALID;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_TYPE;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_IMAGE_ALIVE;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_IMAGE_VALID;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_SIZES;
    VALIDATE_BEGINPASS_DEPTHSTENCILATTACHMENTVIEW_SAMPLECOUNT;
    VALIDATE_BEGINPASS_ATTACHMENTS_EXPECTED;
    VALIDATE_AVP_RENDERPASS_EXPECTED;
    VALIDATE_ASR_RENDERPASS_EXPECTED;
    VALIDATE_APIP_PIPELINE_VALID_ID;
    VALIDATE_APIP_PIPELINE_EXISTS;
    VALIDATE_APIP_PIPELINE_VALID;
    VALIDATE_APIP_PASS_EXPECTED;
    VALIDATE_APIP_PIPELINE_SHADER_ALIVE;
    VALIDATE_APIP_PIPELINE_SHADER_VALID;
    VALIDATE_APIP_COMPUTEPASS_EXPECTED;
    VALIDATE_APIP_RENDERPASS_EXPECTED;
    VALIDATE_APIP_SWAPCHAIN_COLOR_COUNT;
    VALIDATE_APIP_SWAPCHAIN_COLOR_FORMAT;
    VALIDATE_APIP_SWAPCHAIN_DEPTH_FORMAT;
    VALIDATE_APIP_SWAPCHAIN_SAMPLE_COUNT;
    VALIDATE_APIP_ATTACHMENTS_ALIVE;
    VALIDATE_APIP_COLORATTACHMENTS_COUNT;
    VALIDATE_APIP_COLORATTACHMENTS_VIEW_VALID;
    VALIDATE_APIP_COLORATTACHMENTS_IMAGE_VALID;
    VALIDATE_APIP_COLORATTACHMENTS_FORMAT;
    VALIDATE_APIP_DEPTHSTENCILATTACHMENT_VIEW_VALID;
    VALIDATE_APIP_DEPTHSTENCILATTACHMENT_IMAGE_VALID;
    VALIDATE_APIP_DEPTHSTENCILATTACHMENT_FORMAT;
    VALIDATE_APIP_ATTACHMENT_SAMPLE_COUNT;
    VALIDATE_ABND_PASS_EXPECTED;
    VALIDATE_ABND_EMPTY_BINDINGS;
    VALIDATE_ABND_NO_PIPELINE;
    VALIDATE_ABND_PIPELINE_ALIVE;
    VALIDATE_ABND_PIPELINE_VALID;
    VALIDATE_ABND_PIPELINE_SHADER_ALIVE;
    VALIDATE_ABND_PIPELINE_SHADER_VALID;
    VALIDATE_ABND_COMPUTE_EXPECTED_NO_VBUFS;
    VALIDATE_ABND_COMPUTE_EXPECTED_NO_IBUF;
    VALIDATE_ABND_EXPECTED_VBUF;
    VALIDATE_ABND_VBUF_ALIVE;
    VALIDATE_ABND_VBUF_USAGE;
    VALIDATE_ABND_VBUF_VS_SBVIEW_READWRITE;
    VALIDATE_ABND_EXPECTED_NO_IBUF;
    VALIDATE_ABND_EXPECTED_IBUF;
    VALIDATE_ABND_IBUF_ALIVE;
    VALIDATE_ABND_IBUF_USAGE;
    VALIDATE_ABND_IBUF_VS_SBVIEW_READWRITE;
    VALIDATE_ABND_EXPECTED_VIEW_BINDING;
    VALIDATE_ABND_VIEW_ALIVE;
    VALIDATE_ABND_EXPECT_TEXVIEW;
    VALIDATE_ABND_EXPECT_SBVIEW;
    VALIDATE_ABND_SBVIEW_READWRITE_VS_WRITETRANSIENT;
    VALIDATE_ABND_SBVIEW_READONLY_VS_READWRITE;
    VALIDATE_ABND_SBVIEW_READWRITE_VS_READ;
    VALIDATE_ABND_EXPECT_SIMGVIEW;
    VALIDATE_ABND_TEXVIEW_IMAGETYPE_MISMATCH;
    VALIDATE_ABND_TEXVIEW_EXPECTED_MULTISAMPLED_IMAGE;
    VALIDATE_ABND_TEXVIEW_EXPECTED_NON_MULTISAMPLED_IMAGE;
    VALIDATE_ABND_TEXVIEW_EXPECTED_FILTERABLE_IMAGE;
    VALIDATE_ABND_TEXVIEW_EXPECTED_DEPTH_IMAGE;
    VALIDATE_ABND_TEXVIEW_IMAGE_NO_CONTENT;
    VALIDATE_ABND_SIMGVIEW_COMPUTE_PASS_EXPECTED;
    VALIDATE_ABND_SIMGVIEW_IMAGETYPE_MISMATCH;
    VALIDATE_ABND_SIMGVIEW_ACCESSFORMAT;
    VALIDATE_ABND_EXPECTED_SAMPLER_BINDING;
    VALIDATE_ABND_UNEXPECTED_SAMPLER_COMPARE_NEVER;
    VALIDATE_ABND_EXPECTED_SAMPLER_COMPARE_NEVER;
    VALIDATE_ABND_EXPECTED_NONFILTERING_SAMPLER;
    VALIDATE_ABND_SAMPLER_ALIVE;
    VALIDATE_ABND_SAMPLER_VALID;
    VALIDATE_ABND_TEXTURE_BINDING_VS_DEPTHSTENCIL_ATTACHMENT;
    VALIDATE_ABND_TEXTURE_BINDING_VS_COLOR_ATTACHMENT;
    VALIDATE_ABND_TEXTURE_BINDING_VS_RESOLVE_ATTACHMENT;
    VALIDATE_ABND_TEXTURE_VS_STORAGEIMAGE_BINDING;
    VALIDATE_AU_PASS_EXPECTED;
    VALIDATE_AU_NO_PIPELINE;
    VALIDATE_AU_PIPELINE_ALIVE;
    VALIDATE_AU_PIPELINE_VALID;
    VALIDATE_AU_PIPELINE_SHADER_ALIVE;
    VALIDATE_AU_PIPELINE_SHADER_VALID;
    VALIDATE_AU_SIZE;
    VALIDATE_ASREF_RENDERPASS_EXPECTED;
    VALIDATE_ASREF_NO_PIPELINE;
    VALIDATE_ASREF_PIPELINE_ALIVE;
    VALIDATE_ABC_RENDERPASS_EXPECTED;
    VALIDATE_ABC_NO_PIPELINE;
    VALIDATE_ABC_PIPELINE_ALIVE;
    VALIDATE_DRAW_RENDERPASS_EXPECTED;
    VALIDATE_DRAW_BASEELEMENT_GE_ZERO;
    VALIDATE_DRAW_NUMELEMENTS_GE_ZERO;
    VALIDATE_DRAW_NUMINSTANCES_GE_ZERO;
    VALIDATE_DRAW_EX_RENDERPASS_EXPECTED;
    VALIDATE_DRAW_EX_BASEELEMENT_GE_ZERO;
    VALIDATE_DRAW_EX_NUMELEMENTS_GE_ZERO;
    VALIDATE_DRAW_EX_NUMINSTANCES_GE_ZERO;
    VALIDATE_DRAW_EX_BASEINSTANCE_GE_ZERO;
    VALIDATE_DRAW_EX_BASEVERTEX_VS_INDEXED;
    VALIDATE_DRAW_EX_BASEINSTANCE_VS_INSTANCED;
    VALIDATE_DRAW_EX_BASEVERTEX_NOT_SUPPORTED;
    VALIDATE_DRAW_EX_BASEINSTANCE_NOT_SUPPORTED;
    VALIDATE_DRAW_REQUIRED_BINDINGS_OR_UNIFORMS_MISSING;
    VALIDATE_DRAW_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DRAW_WRITE_IMAGE_TRANSIENT_MISSING;
    VALIDATE_DRAW_INDIRECT_RENDERPASS_EXPECTED;
    VALIDATE_DRAW_INDIRECT_BUFFER_USAGE;
    VALIDATE_DRAW_INDIRECT_OFFSET_RANGE;
    VALIDATE_DRAW_INDIRECT_OFFSET_MULTIPLE_4;
    VALIDATE_DRAW_INDIRECT_INDEX_BUFFER_OFFSET;
    VALIDATE_DRAW_INDIRECT_REQUIRED_BINDINGS_OR_UNIFORMS_MISSING;
    VALIDATE_DRAW_INDIRECT_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DRAW_INDIRECT_WRITE_IMAGE_TRANSIENT_MISSING;
    VALIDATE_DRAW_INDIRECT_BUFFER_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DRAW_INDIRECT_BUFFER_VS_SBVIEW_READWRITE;
    VALIDATE_DISPATCH_COMPUTEPASS_EXPECTED;
    VALIDATE_DISPATCH_NUMGROUPSX;
    VALIDATE_DISPATCH_NUMGROUPSY;
    VALIDATE_DISPATCH_NUMGROUPSZ;
    VALIDATE_DISPATCH_REQUIRED_BINDINGS_OR_UNIFORMS_MISSING;
    VALIDATE_DISPATCH_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DISPATCH_WRITE_IMAGE_TRANSIENT_MISSING;
    VALIDATE_DISPATCH_INDIRECT_COMPUTEPASS_EXPECTED;
    VALIDATE_DISPATCH_INDIRECT_BUFFER_USAGE;
    VALIDATE_DISPATCH_INDIRECT_OFFSET_RANGE;
    VALIDATE_DISPATCH_INDIRECT_OFFSET_MULTIPLE_4;
    VALIDATE_DISPATCH_INDIRECT_REQUIRED_BINDINGS_OR_UNIFORMS_MISSING;
    VALIDATE_DISPATCH_INDIRECT_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DISPATCH_INDIRECT_WRITE_IMAGE_TRANSIENT_MISSING;
    VALIDATE_DISPATCH_INDIRECT_BUFFER_WRITE_BUFFER_TRANSIENT_MISSING;
    VALIDATE_DISPATCH_INDIRECT_BUFFER_VS_SBVIEW_READWRITE;
    VALIDATE_WRITEBUFFERUNSEALED_USAGE;
    VALIDATE_WRITEBUFFERTRANSIENT_USAGE;
    VALIDATE_WRITEBUFFERTRANSIENT_WRITE_BEFORE_BIND;
    VALIDATE_WRITEBUFFERTRANSIENT_WRITE_BEFORE_COPY;
    VALIDATE_WRITEBUFFERTRANSIENT_WRITE_BEFORE_INDIRECT;
    VALIDATE_WRITEBUFFERTRANSIENT_DST_OFFSET_ALIGNMENT;
    VALIDATE_WRITEBUFFER_SRC_DATA_POINTER;
    VALIDATE_WRITEBUFFER_SRC_DATA_SIZE;
    VALIDATE_WRITEBUFFER_SIZE;
    VALIDATE_WRITEBUFFER_WRITE_OVERFLOW;
    VALIDATE_WRITEBUFFER_READ_OVERFLOW;
    VALIDATE_WRITEIMAGEUNSEALED_USAGE;
    VALIDATE_WRITEIMAGETRANSIENT_USAGE;
    VALIDATE_WRITEIMAGETRANSIENT_WRITE_BEFORE_BIND;
    VALIDATE_WRITEIMAGETRANSIENT_WRITE_BEFORE_COPY;
    VALIDATE_WRITEIMAGE_SRC_DATA_POINTER;
    VALIDATE_WRITEIMAGE_SRC_DATA_SIZE;
    VALIDATE_WRITEIMAGE_BYTESPERROW;
    VALIDATE_WRITEIMAGE_BYTESPERSLICE;
    VALIDATE_WRITEIMAGE_BYTESPERROW_TOO_SMALL;
    VALIDATE_WRITEIMAGE_BYTESPERSLICE_TOO_SMALL;
    VALIDATE_WRITEIMAGE_MIPLEVEL;
    VALIDATE_WRITEIMAGE_WIDTH;
    VALIDATE_WRITEIMAGE_HEIGHT;
    VALIDATE_WRITEIMAGE_NUMSLICES;
    VALIDATE_WRITEIMAGE_READ_OVERFLOW;
    VALIDATE_WRITEIMAGE_DST_X_RANGE;
    VALIDATE_WRITEIMAGE_DST_Y_RANGE;
    VALIDATE_WRITEIMAGE_DST_SLICE_RANGE;
    VALIDATE_WRITEIMAGE_WRITE_WIDTH_OVERFLOW;
    VALIDATE_WRITEIMAGE_WRITE_HEIGHT_OVERFLOW;
    VALIDATE_WRITEIMAGE_WRITE_NUMSLICES_OVERFLOW;
    VALIDATE_WRITEIMAGE_DST_X_ALIGNMENT;
    VALIDATE_WRITEIMAGE_DST_Y_ALIGNMENT;
    VALIDATE_WRITEIMAGE_WIDTH_MULTIPLE;
    VALIDATE_WRITEIMAGE_HEIGHT_MULTIPLE;
    VALIDATE_SEALBUFFER_RESOURCESTATE;
    VALIDATE_SEALIMAGE_RESOURCESTATE;
    VALIDATE_COPYBUFFERTOBUFFER_INSIDE_PASS;
    VALIDATE_COPYBUFFERTOBUFFER_SRC_VS_DST_BUFFER;
    VALIDATE_COPYBUFFERTOBUFFER_COPY_SRC;
    VALIDATE_COPYBUFFERTOBUFFER_COPY_DST;
    VALIDATE_COPYBUFFERTOBUFFER_ZERO_SIZE;
    VALIDATE_COPYBUFFERTOBUFFER_SRC_OFFSET_ALIGNMENT;
    VALIDATE_COPYBUFFERTOBUFFER_DST_OFFSET_ALIGNMENT;
    VALIDATE_COPYBUFFERTOBUFFER_SRC_OVERFLOW;
    VALIDATE_COPYBUFFERTOBUFFER_DST_OVERFLOW;
    VALIDATE_COPYBUFFERTOBUFFER_WEBGL2_INDEX_BUFFER;
    VALIDATE_COPYBUFFERTOBUFFER_SRC_TRANSIENT_MISSING;
    VALIDATE_COPYBUFFERTOIMAGE_DEPTH_FORMAT_NOT_ALLOWED;
    VALIDATE_COPYBUFFERTOIMAGE_WEBGL2_INDEX_BUFFER;
    VALIDATE_COPYBUFFERTOIMAGE_BYTESPERROW_TOO_SMALL;
    VALIDATE_COPYBUFFERTOIMAGE_BYTESPERSLICE_TOO_SMALL;
    VALIDATE_COPYBUFFERTOIMAGE_SRC_STAGING_INDEX_BUFFER;
    VALIDATE_COPYBUFFERTOIMAGE_SRC_STAGING_BUFFER;
    VALIDATE_COPYBUFFERTOIMAGE_INSIDE_PASS;
    VALIDATE_COPYBUFFERTOIMAGE_COPY_SRC;
    VALIDATE_COPYBUFFERTOIMAGE_COPY_DST;
    VALIDATE_COPYBUFFERTOIMAGE_SRC_OFFSET_ALIGNMENT;
    VALIDATE_COPYBUFFERTOIMAGE_BYTESPERROW_MULTIPLE_BLOCKSIZE;
    VALIDATE_COPYBUFFERTOIMAGE_BYTESPERROW_MULTIPLE_256;
    VALIDATE_COPYBUFFERTOIMAGE_BYTESPERSLICE;
    VALIDATE_COPYBUFFERTOIMAGE_SRC_OVERFLOW;
    VALIDATE_COPYBUFFERTOIMAGE_DST_MIPLEVEL;
    VALIDATE_COPYBUFFERTOIMAGE_DST_WIDTH;
    VALIDATE_COPYBUFFERTOIMAGE_DST_HEIGHT;
    VALIDATE_COPYBUFFERTOIMAGE_DST_WIDTH_MULTIPLE;
    VALIDATE_COPYBUFFERTOIMAGE_DST_HEIGHT_MULTIPLE;
    VALIDATE_COPYBUFFERTOIMAGE_DST_NUMSLICES;
    VALIDATE_COPYBUFFERTOIMAGE_DST_X_RANGE;
    VALIDATE_COPYBUFFERTOIMAGE_DST_Y_RANGE;
    VALIDATE_COPYBUFFERTOIMAGE_DST_X_ALIGNMENT;
    VALIDATE_COPYBUFFERTOIMAGE_DST_Y_ALIGNMENT;
    VALIDATE_COPYBUFFERTOIMAGE_DST_SLICE_RANGE;
    VALIDATE_COPYBUFFERTOIMAGE_DST_WIDTH_OVERFLOW;
    VALIDATE_COPYBUFFERTOIMAGE_DST_HEIGHT_OVERFLOW;
    VALIDATE_COPYBUFFERTOIMAGE_DST_NUMSLICES_OVERFLOW;
    VALIDATE_COPYBUFFERTOIMAGE_SRC_TRANSIENT_MISSING;
    VALIDATE_COPYIMAGETOIMAGE_SRC_VS_DST_IMAGE;
    VALIDATE_COPYIMAGETOIMAGE_INSIDE_PASS;
    VALIDATE_COPYIMAGETOIMAGE_COPY_SRC;
    VALIDATE_COPYIMAGETOIMAGE_COPY_DST;
    VALIDATE_COPYIMAGETOIMAGE_3D_VS_OTHER;
    VALIDATE_COPYIMAGETOIMAGE_SRC_VS_DST_FORMAT;
    VALIDATE_COPYIMAGETOIMAGE_RENDERABLE;
    VALIDATE_COPYIMAGETOIMAGE_MSAA;
    VALIDATE_COPYIMAGETOIMAGE_WHOLE_MIPLEVEL;
    VALIDATE_COPYIMAGETOIMAGE_SRC_VS_DST_SIZE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_MIPLEVEL;
    VALIDATE_COPYIMAGETOIMAGE_SRC_WIDTH;
    VALIDATE_COPYIMAGETOIMAGE_SRC_HEIGHT;
    VALIDATE_COPYIMAGETOIMAGE_DST_MIPLEVEL;
    VALIDATE_COPYIMAGETOIMAGE_DST_WIDTH;
    VALIDATE_COPYIMAGETOIMAGE_DST_HEIGHT;
    VALIDATE_COPYIMAGETOIMAGE_SRC_WIDTH_MULTIPLE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_HEIGHT_MULTIPLE;
    VALIDATE_COPYIMAGETOIMAGE_DST_WIDTH_MULTIPLE;
    VALIDATE_COPYIMAGETOIMAGE_DST_HEIGHT_MULTIPLE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_NUMSLICES;
    VALIDATE_COPYIMAGETOIMAGE_DST_NUMSLICES;
    VALIDATE_COPYIMAGETOIMAGE_SRC_X_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_DST_X_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_Y_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_DST_Y_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_X_ALIGNMENT;
    VALIDATE_COPYIMAGETOIMAGE_DST_X_ALIGNMENT;
    VALIDATE_COPYIMAGETOIMAGE_SRC_Y_ALIGNMENT;
    VALIDATE_COPYIMAGETOIMAGE_DST_Y_ALIGNMENT;
    VALIDATE_COPYIMAGETOIMAGE_SRC_SLICE_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_DST_SLICE_RANGE;
    VALIDATE_COPYIMAGETOIMAGE_SRC_WIDTH_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_DST_WIDTH_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_SRC_HEIGHT_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_DST_HEIGHT_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_SRC_NUMSLICES_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_DST_NUMSLICES_OVERFLOW;
    VALIDATE_COPYIMAGETOIMAGE_SRC_TRANSIENT_MISSING;
    VALIDATION_FAILED;
}

sg_environment_defaults :: struct {
    color_format : sg_pixel_format;
    depth_format : sg_pixel_format;
    sample_count : s32;
}

sg_metal_environment :: struct {
    device : *void;
}

sg_d3d11_environment :: struct {
    device : *void;
    device_context : *void;
}

sg_wgpu_environment :: struct {
    device : *void;
}

sg_vulkan_environment :: struct {
    instance : *void;
    physical_device : *void;
    device : *void;
    queue : *void;
    queue_family_index : u32;
}

sg_environment :: struct {
    defaults : sg_environment_defaults;
    metal : sg_metal_environment;
    d3d11 : sg_d3d11_environment;
    wgpu : sg_wgpu_environment;
    vulkan : sg_vulkan_environment;
}

sg_commit_listener :: struct {
    func : (a0: *void) #c_call;
    user_data : *void;
}

sg_allocator :: struct {
    alloc_fn : (a0: u64, a1: *void) -> *void #c_call;
    free_fn : (a0: *void, a1: *void) #c_call;
    user_data : *void;
}

sg_logger :: struct {
    func : (a0: *u8, a1: u32, a2: u32, a3: *u8, a4: u32, a5: *u8, a6: *void) #c_call;
    user_data : *void;
}

sg_d3d11_desc :: struct {
    shader_debugging : bool;
}

sg_metal_desc :: struct {
    force_managed_storage_mode : bool;
    use_command_buffer_with_retained_references : bool;
}

sg_wgpu_desc :: struct {
    disable_bindgroups_cache : bool;
    bindgroups_cache_size : s32;
}

sg_vulkan_desc :: struct {
    copy_staging_buffer_size : s32;
    transient_staging_buffer_size : s32;
    descriptor_buffer_size : s32;
}

sg_desc :: struct {
    _ : u32;
    buffer_pool_size : s32;
    image_pool_size : s32;
    sampler_pool_size : s32;
    shader_pool_size : s32;
    pipeline_pool_size : s32;
    view_pool_size : s32;
    uniform_buffer_size : s32;
    max_commit_listeners : s32;
    disable_validation : bool;
    enforce_portable_limits : bool;
    d3d11 : sg_d3d11_desc;
    metal : sg_metal_desc;
    wgpu : sg_wgpu_desc;
    vulkan : sg_vulkan_desc;
    allocator : sg_allocator;
    logger : sg_logger;
    environment : sg_environment;
    _ : u32;
}

sg_d3d11_buffer_info :: struct {
    buf : *void;
}

sg_d3d11_image_info :: struct {
    tex2d : *void;
    tex3d : *void;
    res : *void;
}

sg_d3d11_sampler_info :: struct {
    smp : *void;
}

sg_d3d11_shader_info :: struct {
    cbufs : [8]*void;
    vs : *void;
    fs : *void;
}

sg_d3d11_pipeline_info :: struct {
    il : *void;
    rs : *void;
    dss : *void;
    bs : *void;
}

sg_d3d11_view_info :: struct {
    srv : *void;
    uav : *void;
    rtv : *void;
    dsv : *void;
}

sg_mtl_buffer_info :: struct {
    buf : [2]*void;
    active_slot : s32;
}

sg_mtl_image_info :: struct {
    tex : [2]*void;
    active_slot : s32;
}

sg_mtl_sampler_info :: struct {
    smp : *void;
}

sg_mtl_shader_info :: struct {
    vertex_lib : *void;
    fragment_lib : *void;
    vertex_func : *void;
    fragment_func : *void;
}

sg_mtl_pipeline_info :: struct {
    rps : *void;
    dss : *void;
}

sg_wgpu_buffer_info :: struct {
    buf : *void;
}

sg_wgpu_image_info :: struct {
    tex : *void;
}

sg_wgpu_sampler_info :: struct {
    smp : *void;
}

sg_wgpu_shader_info :: struct {
    vs_mod : *void;
    fs_mod : *void;
    bgl : *void;
}

sg_wgpu_pipeline_info :: struct {
    render_pipeline : *void;
    compute_pipeline : *void;
}

sg_wgpu_view_info :: struct {
    view : *void;
}

sg_gl_buffer_info :: struct {
    buf : [2]u32;
    active_slot : s32;
}

sg_gl_image_info :: struct {
    tex : [2]u32;
    tex_target : u32;
    active_slot : s32;
}

sg_gl_sampler_info :: struct {
    smp : u32;
}

sg_gl_shader_info :: struct {
    prog : u32;
}

sg_gl_view_info :: struct {
    tex_view : [2]u32;
    msaa_render_buffer : u32;
    msaa_resolve_frame_buffer : u32;
}

